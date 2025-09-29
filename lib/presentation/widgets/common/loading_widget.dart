// lib/presentation/widgets/common/loading_widget.dart
import 'package:flutter/material.dart';

enum LoadingType { circular, linear, dots, heart }

class LoadingWidget extends StatefulWidget {
  final LoadingType type;
  final Color? color;
  final double? size;
  final String? message;

  const LoadingWidget({
    super.key,
    this.type = LoadingType.circular,
    this.color,
    this.size,
    this.message,
  });

  const LoadingWidget.circular({
    super.key,
    this.color,
    this.size,
    this.message,
  }) : type = LoadingType.circular;

  const LoadingWidget.linear({
    super.key,
    this.color,
    this.size,
    this.message,
  }) : type = LoadingType.linear;

  const LoadingWidget.dots({
    super.key,
    this.color,
    this.size,
    this.message,
  }) : type = LoadingType.dots;

  const LoadingWidget.heart({
    super.key,
    this.color,
    this.size,
    this.message,
  }) : type = LoadingType.heart;

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _heartController;
  late Animation<double> _heartAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _heartController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _heartAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _heartController,
      curve: Curves.easeInOut,
    ));

    if (widget.type == LoadingType.heart) {
      _heartController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _heartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).primaryColor;
    final size = widget.size ?? 40.0;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLoadingIndicator(color, size),
          if (widget.message != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.message!,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator(Color color, double size) {
    switch (widget.type) {
      case LoadingType.circular:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            strokeWidth: 3,
          ),
        );

      case LoadingType.linear:
        return SizedBox(
          width: size * 2,
          child: LinearProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(color),
            backgroundColor: color.withOpacity(0.2),
          ),
        );

      case LoadingType.dots:
        return _buildDotsIndicator(color, size);

      case LoadingType.heart:
        return _buildHeartIndicator(color, size);
    }
  }

  Widget _buildDotsIndicator(Color color, double size) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final progress = (_controller.value + delay) % 1.0;
            final opacity = progress < 0.5 
                ? progress * 2 
                : 2.0 - (progress * 2);
                
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: size / 4,
              height: size / 4,
              decoration: BoxDecoration(
                color: color.withOpacity(opacity),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildHeartIndicator(Color color, double size) {
    return AnimatedBuilder(
      animation: _heartAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _heartAnimation.value,
          child: Icon(
            Icons.favorite,
            size: size,
            color: color,
          ),
        );
      },
    );
  }
}

// Full-screen loading overlay
class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? message;
  final LoadingType loadingType;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.message,
    this.loadingType = LoadingType.circular,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black54,
            child: LoadingWidget(
              type: loadingType,
              message: message,
            ),
          ),
      ],
    );
  }
}