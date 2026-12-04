import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_shaders/flutter_shaders.dart';
import 'dart:ui';
import 'shader_builder.dart';
import 'shader_params.dart';

class DistortedMotionShaderBuilder extends CustomShaderBuilder {
  const DistortedMotionShaderBuilder();

  @override
  bool get requiresImageSampler => true;

  @override
  Duration? get animationDuration => null; // Unbounded animation

  @override
  void setUniforms(
    FragmentShader shader,
    Size size,
    double time, {
    ShaderParamValues paramValues = const {},
  }) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height);
  }

  @override
  Widget buildShader(
    ShaderMetadata metadata,
    FragmentShader shader,
    Size size,
    double time,
    Widget? child, {
    ShaderParamValues paramValues = const {},
  }) {
    return _ShaderWidget(shader: shader);
  }

  @override
  Widget? childBuilder(BuildContext context) {
    return null;
  }
}

class _ShaderWidget extends StatefulWidget {
  final FragmentShader shader;

  const _ShaderWidget({required this.shader});

  @override
  State<_ShaderWidget> createState() => _ShaderWidgetState();
}

class _ShaderWidgetState extends State<_ShaderWidget> with SingleTickerProviderStateMixin {
  final scrollController = ScrollController();
  final ValueNotifier<double> _velocity = ValueNotifier(0);
  Ticker? _ticker;
  double _lastPosition = 0.0;
  double _smoothedVelocity = 0.0;
  static const double alpha = 0.1; // Smoothing factor

  @override
  void initState() {
    super.initState();
    widget.shader.setFloat(3, 0.0); // Initial velocity y
    _ticker = createTicker((_) {
      if (scrollController.hasClients) {
        final newPosition = scrollController.position.pixels;
        final velocity = newPosition - _lastPosition;
        _smoothedVelocity = (alpha * velocity) + (1.0 - alpha) * _smoothedVelocity;
        _lastPosition = newPosition;
        _velocity.value = _smoothedVelocity;
        widget.shader.setFloat(3, _smoothedVelocity);
      }
    });
    _ticker?.start();
  }

  @override
  void didUpdateWidget(covariant _ShaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shader != widget.shader) {
      widget.shader.setFloat(3, _smoothedVelocity);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    scrollController.dispose();
    _velocity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listView = ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: index.isEven ? Colors.blue : Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
    );
    return Stack(
      children: [
        AnimatedSampler(
          (image, size, canvas) {
            widget.shader.setImageSampler(0, image);
            canvas.drawRect(
              Rect.fromLTWH(0, 0, size.width, size.height),
              Paint()..shader = widget.shader,
            );
          },
          child: listView,
        ),
        Positioned(
          bottom: 16,
          left: 16,
          child: ValueListenableBuilder(
            valueListenable: _velocity,
            builder: (context, value, child) {
              return Text('Velocity: ${value.toStringAsFixed(2)}');
            },
          ),
        ),
      ],
    );
  }
}
