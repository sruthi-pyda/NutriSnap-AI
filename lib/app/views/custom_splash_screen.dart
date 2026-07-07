import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/theme/app_colors.dart';
import '../core/constants/app_dimensions.dart';

class CustomSplashScreen extends StatefulWidget {
  const CustomSplashScreen({super.key});

  @override
  State<CustomSplashScreen> createState() => _CustomSplashScreenState();
}

class _CustomSplashScreenState extends State<CustomSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _greetFadeAnimation;
  late Animation<double> _pulseAnimation;

  final List<String> _greetings = [
    "Tracking your nutrition journey...",
    "Preparing your personalized insights...",
    "Loading your meal dashboard...",
    "Getting things ready for you...",
  ];

  late String _greetMessage;

  @override
  void initState() {
    super.initState();
    _greetMessage = _greetings[math.Random().nextInt(_greetings.length)];

    // Ripple animation - continuous loop
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    // Fade in animation for main text
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _greetFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    // Subtle pulse animation for the text
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = Responsive.getScreenHeight(context);

    // Responsive font sizes
    final titleFontSize = Responsive.getResponsiveSize(context, 48, 64, 80);
    final greetFontSize = Responsive.getResponsiveSize(context, 14, 16, 18);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated THAL AI text with ripple effect
            AnimatedBuilder(
              animation: Listenable.merge([
                _rippleController,
                _fadeAnimation,
                _pulseAnimation,
              ]),
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _pulseAnimation.value,
                    child: ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          colors: const [
                            Colors.white54,
                            Colors.white,
                            Colors.white,
                            Colors.white54,
                          ],
                          stops: const [0.0, 0.4, 0.6, 1.0],
                          begin: Alignment(-2.0 + 4.0 * _rippleController.value, 0),
                          end: Alignment(-1.0 + 4.0 * _rippleController.value, 0),
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.srcIn,
                      child: Text(
                        'THAL AI',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 8,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: screenHeight * 0.04),

            // Greeting message with fade animation
            AnimatedBuilder(
              animation: _greetFadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _greetFadeAnimation.value,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.getResponsiveSize(context, 32, 48, 64),
                    ),
                    child: Text(
                      _greetMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: greetFontSize,
                        color: AppColors.secondaryText,
                        fontFamily: 'Inter',
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: screenHeight * 0.06),

            // Loading indicator
            AnimatedBuilder(
              animation: _greetFadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _greetFadeAnimation.value,
                  child: _RippleLoader(
                    controller: _rippleController,
                    size: Responsive.getResponsiveSize(context, 40, 48, 56),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Custom ripple loader widget
class _RippleLoader extends StatelessWidget {
  final AnimationController controller;
  final double size;

  const _RippleLoader({
    required this.controller,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _RipplePainter(
              progress: controller.value,
              color: AppColors.primaryText,
            ),
          );
        },
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final double progress;
  final Color color;

  _RipplePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Draw multiple ripple circles
    for (int i = 0; i < 3; i++) {
      final rippleProgress = (progress + i * 0.33) % 1.0;
      final radius = maxRadius * rippleProgress;
      final opacity = (1.0 - rippleProgress).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = color.withValues(alpha: opacity * 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, paint);
    }

    // Center dot
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 3, dotPaint);
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
