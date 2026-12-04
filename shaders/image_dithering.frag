#version 460 core
precision mediump float;

#include <flutter/runtime_effect.glsl>

// Image Dithering by paper.design (https://shaders.paper.design)
// Ported to Flutter from https://github.com/paper-design/shaders (MIT)
// Optimized for Flutter Impeller & Skwasm:
// - Coherent uniform branching samples 1 texture outside crossfades (2 during
//   crossfades) instead of unconditionally sampling all 3 every pixel.
// - Unrolled division-free Bayer threshold math (no pow/mod/loop per pixel).

uniform vec2 iResolution;
uniform float iTime;
uniform float iImageAspect;
uniform float iImage2Aspect;
uniform float iImage3Aspect;
uniform float u_ditherType;
uniform float u_pxSize;
uniform float u_colorSteps;
uniform float u_originalColors;
uniform float u_inverted;
uniform vec3 u_colorFront;
uniform vec3 u_colorBack;
uniform vec3 u_colorHighlight;
uniform sampler2D u_image;
uniform sampler2D u_image2;
uniform sampler2D u_image3;

out vec4 fragColor;

const float TYPE_CYCLE_SECONDS = 3.0;
const float IMAGE_CYCLE_SECONDS = 6.0;
const float IMAGE_FADE_SECONDS = 0.7;

vec2 coverUV(vec2 uv, float canvasAspect, float imageAspect) {
  vec2 scale = (canvasAspect > imageAspect)
    ? vec2(1.0, imageAspect / canvasAspect)
    : vec2(canvasAspect / imageAspect, 1.0);
  return (uv - 0.5) * scale + 0.5;
}

vec4 sampleSlot(int idx, vec2 uv, float canvasAspect) {
  if (idx == 0) {
    return texture(u_image, coverUV(uv, canvasAspect, iImageAspect));
  } else if (idx == 1) {
    return texture(u_image2, coverUV(uv, canvasAspect, iImage2Aspect));
  } else {
    return texture(u_image3, coverUV(uv, canvasAspect, iImage3Aspect));
  }
}

// Uniform-coherent image sampling: slot and fade depend only on iTime, so all
// GPU threads take the same branch (1 fetch during steady state, 2 during fade).
vec4 sampleImages(vec2 uv, float canvasAspect) {
  float cyclePos = mod(iTime, IMAGE_CYCLE_SECONDS);
  int slot = int(mod(floor(iTime / IMAGE_CYCLE_SECONDS), 3.0));
  float fade = smoothstep(IMAGE_CYCLE_SECONDS - IMAGE_FADE_SECONDS, IMAGE_CYCLE_SECONDS, cyclePos);

  vec4 current = sampleSlot(slot, uv, canvasAspect);
  if (fade <= 0.001) {
    return current;
  }
  int nextSlot = (slot == 2) ? 0 : (slot + 1);
  vec4 next = sampleSlot(nextSlot, uv, canvasAspect);
  return mix(current, next, fade);
}

float hash21(vec2 p) {
  p = fract(p * vec2(0.3183099, 0.3678794)) + 0.1;
  p += dot(p, p + 19.19);
  return fract(p.x * p.y);
}

// Base 2x2 Bayer cell value in {0, 1, 2, 3} for bit pair (bx, by) in {0, 1}.
// Matches M(2) = [[0, 2], [3, 1]] -> (2*x + 3*y) mod 4.
float bayerCell(vec2 bit) {
  float raw = 2.0 * bit.x + 3.0 * bit.y;
  return raw - 4.0 * step(4.0, raw);
}

// Unrolled, division-free Bayer matrices (identical to recursive M(2n) construction).
float bayer2(vec2 p) {
  vec2 b0 = floor(fract(p * 0.5) * 2.0);
  return bayerCell(b0) * 0.25;
}

float bayer4(vec2 p) {
  vec2 q = floor(fract(p * 0.25) * 4.0);
  vec2 b0 = floor(fract(q * 0.5) * 2.0);
  vec2 b1 = floor(q * 0.5);
  return (bayerCell(b0) * 4.0 + bayerCell(b1)) * 0.0625;
}

float bayer8(vec2 p) {
  vec2 q = floor(fract(p * 0.125) * 8.0);
  vec2 b0 = floor(fract(q * 0.5) * 2.0);
  vec2 q1 = floor(q * 0.5);
  vec2 b1 = floor(fract(q1 * 0.5) * 2.0);
  vec2 b2 = floor(q1 * 0.5);
  return (bayerCell(b0) * 16.0 + bayerCell(b1) * 4.0 + bayerCell(b2)) * 0.015625;
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;

  float pxSize = max(u_pxSize, 1.0);
  vec2 invRes = 1.0 / iResolution;
  vec2 pxSizeUV = (fragCoord - 0.5 * iResolution) / pxSize;
  vec2 cellCoord = floor(pxSizeUV);
  vec2 canvasPixelizedUV = (cellCoord + 0.5) * pxSize;
  vec2 normalizedUV = canvasPixelizedUV * invRes + 0.5;

  vec4 image = sampleImages(normalizedUV, iResolution.x * invRes.y);

  int type = (u_ditherType < 0.5)
    ? (1 + int(mod(floor(iTime / TYPE_CYCLE_SECONDS), 4.0)))
    : int(floor(u_ditherType + 0.5));

  float lum = dot(vec3(0.2126, 0.7152, 0.0722), image.rgb);
  lum = (u_inverted > 0.5) ? (1.0 - lum) : lum;

  float dithering;
  if (type == 1) {
    dithering = step(hash21(canvasPixelizedUV), lum);
  } else if (type == 2) {
    dithering = bayer2(cellCoord);
  } else if (type == 3) {
    dithering = bayer4(cellCoord);
  } else {
    dithering = bayer8(cellCoord);
  }

  float colorSteps = max(floor(u_colorSteps), 1.0);
  float brightness = clamp(lum + (dithering - 0.5) / colorSteps, 0.0, 1.0) * image.a;
  float quantLum = floor(brightness * colorSteps + 0.5) / colorSteps;

  vec3 color;
  float opacity;

  if (u_originalColors > 0.5) {
    vec3 normColor = image.rgb / max(lum, 0.001);
    color = normColor * quantLum;

    float quantAlpha = floor(image.a * colorSteps + 0.5) / colorSteps;
    opacity = mix(quantLum, 1.0, quantAlpha);
  } else {
    vec3 fgColor = mix(u_colorFront, u_colorHighlight, step(1.02 - 0.02 * colorSteps, brightness));
    color = mix(u_colorBack, fgColor, quantLum);
    opacity = 1.0;
  }

  fragColor = vec4(color, opacity);
}
