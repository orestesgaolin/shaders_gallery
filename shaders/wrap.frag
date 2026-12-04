#version 460 core
precision highp float;

#include <flutter/runtime_effect.glsl>

// Wrap — Inspired by Spotify Wrapped
// Ported from ittybitty.dev (https://ittybitty.dev/shaders/wrap) by Blake Cyze (MIT License)
// Heat through a false-colour camera: concentric rings, soft diagonal streaks,
// or broad rainbow bands mapped through thermal palettes with moving film grain.

uniform vec2 iResolution;
uniform float iTime;
uniform float u_look;       // 0 = Arcs, 1 = Ribbons, 2 = Rainbow
uniform float u_palette;    // 0 = Violet & Olive, 1 = Lime & Cyan, 2 = Prism, 3 = Custom
uniform float u_heat;       // 0.3 .. 1.6
uniform float u_scale;      // 0.5 .. 2.0
uniform float u_turn;       // -180 .. 180 degrees
uniform float u_warp;       // 0.0 .. 1.0
uniform float u_grain;      // 0.0 .. 2.0
uniform float u_mirror;     // 0 or 1
uniform vec3 u_colorCold;   // Custom palette cold stop
uniform vec3 u_colorMid;    // Custom palette mid stop
uniform vec3 u_colorHot;    // Custom palette hot stop

out vec4 fragColor;

const float DEG2RAD = 0.017453292519943295;
const float TWO_PI = 6.28318530718;

float hash12(vec2 p) {
  vec3 q = fract(p.xyx * 0.1031);
  q += dot(q, q.yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}

float hash11(float p) {
  p = fract(p * 0.1031);
  p *= p + 33.33;
  p *= p + p;
  return fract(p);
}

float noise(vec2 x) {
  vec2 i = floor(x);
  vec2 f = fract(x);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x),
    mix(hash12(i + vec2(0.0, 1.0)), hash12(i + 1.0), f.x),
    f.y
  );
}

// Heat from one source on the edge that dir points at.
// p is in canvas heights with y down; edge is distance from centre to that edge.
float heatField(
  vec2 p,
  vec2 mid,
  vec2 dir,
  float reach,
  float t,
  float form,
  float density,
  float focus,
  float bend,
  float depth,
  float spread,
  float taper,
  float shape,
  float offset,
  vec3 glowCfg,
  float warpAmt,
  vec4 streakCfg,
  float scaleAmt
) {
  float aspect = 2.0 * mid.x;
  float edge = min(0.5 / max(abs(dir.y), 1e-3), 0.5 * aspect / max(abs(dir.x), 1e-3));
  vec2 v = p - mid;

  // Source frame: u across the edge, e the distance in from it.
  float u = dot(v, vec2(-dir.y, dir.x)) / scaleAmt;
  float e = (edge + reach - dot(v, dir)) / scaleAmt;

  if (warpAmt > 0.0) {
    vec2 w = vec2(
      noise(vec2(u, e) * 2.3 + vec2(t * 0.35, 1.7)),
      noise(vec2(u, e) * 2.3 + vec2(4.1, -t * 0.3))
    ) - 0.5;
    u += warpAmt * w.x;
    e += warpAmt * w.y;
  }

  if (form > 0.5) {
    // Streaks: soft, stretched blobs along the edge sliding slowly over time.
    float cell = streakCfg.x;
    float x = u / cell + t * 0.09;
    float id = floor(x);
    float h = 0.0;
    for (int i = -4; i <= 4; i++) {
      float c = id + float(i);
      float dx = (x - c - hash11(c * 1.37 + 0.5)) * cell;
      float len = cell * mix(0.6, 1.4, hash11(c * 2.11 + 3.1));
      float lane = streakCfg.y +
        streakCfg.z * (hash11(c * 3.07 + 7.3) - 0.5) * 2.0 +
        0.025 * sin(t * 0.9 + TWO_PI * hash11(c * 9.1 + 2.3));
      float th = streakCfg.w * mix(0.6, 1.3, hash11(c * 5.03 + 1.9));
      float de = e - lane - 0.15 * dx * (hash11(c * 7.7 + 4.4) - 0.5);
      h += mix(0.55, 1.05, hash11(c * 4.21 + 9.7)) * exp(-dx * dx / (len * len) - de * de / (th * th));
    }
    float ein0 = max(e, 0.0);
    float haze = glowCfg.x * exp(-(ein0 * ein0 + u * u * glowCfg.z * glowCfg.z) / (glowCfg.y * glowCfg.y));
    return haze + (1.0 - haze) * (1.0 - exp(-2.4 * h));
  }

  float ein = max(e, 0.0);
  float eo = ein - offset;
  float reachEnv = (eo * eo + u * u * taper * taper) / (spread * spread);
  float reachGlow = (ein * ein + u * u * glowCfg.z * glowCfg.z) / (glowCfg.y * glowCfg.y);
  if (reachEnv > 5.0 && pow(reachEnv, shape) > 9.3 && (glowCfg.x == 0.0 || reachGlow > 9.3)) {
    return 0.0;
  }

  float d = max(focus + e - bend * u * u, 1e-3);
  float ring = 0.5 + 0.5 * cos(TWO_PI * (density * log(d) + t * 0.18));
  ring = 1.0 - depth * (1.0 - ring);
  float env = exp(-pow(reachEnv, shape));
  float glow = glowCfg.x * exp(-reachGlow);
  return glow + (1.0 - glow) * env * ring;
}

vec3 sample9Stops(
  float x,
  vec3 c0, vec3 c1, vec3 c2, vec3 c3, vec3 c4, vec3 c5, vec3 c6, vec3 c7, vec3 c8
) {
  float s = clamp(x, 0.0, 1.0) * 8.0;
  vec3 col = mix(c0, c1, clamp(s, 0.0, 1.0));
  col = mix(col, c2, clamp(s - 1.0, 0.0, 1.0));
  col = mix(col, c3, clamp(s - 2.0, 0.0, 1.0));
  col = mix(col, c4, clamp(s - 3.0, 0.0, 1.0));
  col = mix(col, c5, clamp(s - 4.0, 0.0, 1.0));
  col = mix(col, c6, clamp(s - 5.0, 0.0, 1.0));
  col = mix(col, c7, clamp(s - 6.0, 0.0, 1.0));
  col = mix(col, c8, clamp(s - 7.0, 0.0, 1.0));
  return col;
}

vec3 mapPalette(float f, int pal) {
  if (pal == 1) {
    // Lime & Cyan
    return sample9Stops(
      f,
      vec3(0.110, 0.110, 0.110),
      vec3(0.176, 0.263, 0.133),
      vec3(0.251, 0.455, 0.149),
      vec3(0.439, 0.435, 0.184),
      vec3(0.847, 0.337, 0.333),
      vec3(0.557, 0.471, 0.886),
      vec3(0.627, 0.749, 0.996),
      vec3(0.537, 0.855, 0.933),
      vec3(0.188, 0.737, 0.788)
    );
  }
  if (pal == 2) {
    // Prism
    return sample9Stops(
      f,
      vec3(0.110, 0.110, 0.110),
      vec3(0.204, 0.165, 0.149),
      vec3(0.553, 0.255, 0.220),
      vec3(0.561, 0.478, 0.243),
      vec3(0.145, 0.718, 0.455),
      vec3(0.176, 0.506, 0.894),
      vec3(0.290, 0.592, 0.961),
      vec3(0.561, 0.780, 0.992),
      vec3(0.655, 0.976, 1.000)
    );
  }
  if (pal == 3) {
    // Custom 3-stop thermal ramp with bright highlight crown
    float t = clamp(f, 0.0, 1.0);
    vec3 col = mix(u_colorCold, u_colorMid, smoothstep(0.0, 0.45, t));
    col = mix(col, u_colorHot, smoothstep(0.42, 0.92, t));
    col = mix(col, vec3(1.0), smoothstep(0.92, 1.0, t) * 0.35);
    return col;
  }
  // Violet & Olive (default)
  return sample9Stops(
    f,
    vec3(0.110, 0.110, 0.110),
    vec3(0.169, 0.141, 0.282),
    vec3(0.267, 0.224, 0.624),
    vec3(0.380, 0.467, 0.804),
    vec3(0.412, 0.604, 0.608),
    vec3(0.333, 0.471, 0.110),
    vec3(0.471, 0.631, 0.376),
    vec3(0.616, 0.808, 0.714),
    vec3(1.000, 0.996, 1.000)
  );
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  float aspect = iResolution.x / max(iResolution.y, 1.0);
  vec2 p = fragCoord / max(iResolution.y, 1.0);
  vec2 mid = vec2(0.5 * aspect, 0.5);

  int look = int(floor(u_look + 0.5));
  int pal = int(floor(u_palette + 0.5));

  // Look preset parameters matching ittybitty.dev/shaders/wrap
  float form = 0.0;
  float baseAngle = 0.0;
  float intensity = 0.946;
  float density = 9.26;
  float focus = 0.57;
  float bend = 2.88;
  float depth = 1.0;
  float spread = 0.181;
  float taper = 1.46;
  float shape = 1.27;
  float offset = 0.0;
  vec3 glowCfg = vec3(0.62, 0.122, 0.46);
  float baseWarp = 0.0;
  vec4 mirrorCfg = vec4(0.95, 0.01, 0.0, 0.17); // strength, extra reach, angle delta, phase
  vec4 streakCfg = vec4(0.35, 0.2, 0.12, 0.07);

  if (look == 1) {
    // Ribbons
    form = 1.0;
    baseAngle = 28.0;
    intensity = 1.1;
    glowCfg = vec3(0.12, 0.3, 0.3);
    baseWarp = 0.3;
    mirrorCfg = vec4(0.8, 0.1, 0.0, 0.17);
    streakCfg = vec4(0.22, 0.22, 0.14, 0.055);
  } else if (look == 2) {
    // Rainbow
    form = 0.0;
    baseAngle = 192.0;
    intensity = 0.97;
    density = 11.05;
    focus = 1.137;
    bend = -0.74;
    depth = 0.7;
    spread = 0.136;
    taper = 0.33;
    shape = 3.0;
    offset = 0.22;
    glowCfg = vec3(0.0, 0.122, 0.46);
    mirrorCfg = vec4(0.91, 0.204, 20.3, 0.0);
  }

  float t = iTime + 2.71;
  float scaleAmt = max(u_scale, 0.2);
  float warpAmt = baseWarp + u_warp;
  float a1 = (baseAngle + u_turn) * DEG2RAD;
  float a2 = (baseAngle + u_turn + 180.0 + mirrorCfg.z) * DEG2RAD;
  vec2 dir1 = vec2(sin(a1), cos(a1));
  vec2 dir2 = vec2(sin(a2), cos(a2));

  float f = heatField(
    p, mid, dir1, 0.0, t,
    form, density, focus, bend, depth, spread, taper, shape, offset, glowCfg, warpAmt, streakCfg, scaleAmt
  );

  if (u_mirror > 0.5) {
    float f2 = heatField(
      p, mid, dir2, mirrorCfg.y, t + mirrorCfg.w / 0.18,
      form, density, focus, bend, depth, spread, taper, shape, offset, glowCfg, warpAmt, streakCfg, scaleAmt
    );
    f = max(f, mirrorCfg.x * f2);
  }

  vec3 colour = mapPalette(f * intensity * u_heat, pal);

  // Moving grey film grain: faint in shadows, strongest in mid-tones.
  float frameStep = floor(iTime * 60.0);
  vec2 grainCoord = floor(fragCoord * 0.75) + vec2(fract(frameStep * 0.381966) * 257.0, fract(frameStep * 0.618033) * 193.0);
  float g = hash12(grainCoord) - 0.5;
  float lum = dot(colour, vec3(0.2126, 0.7152, 0.0722));
  colour += g * u_grain * (6.4 + 78.0 * lum * (1.0 - lum)) / 255.0;

  fragColor = vec4(clamp(colour, 0.0, 1.0), 1.0);
}
