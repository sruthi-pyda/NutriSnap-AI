import 'dart:math';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/theme/font_manager.dart';
import 'package:thalai/app/services/connectivity_service.dart';

class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _gradientController;
  late final List<_FloatingIcon> _icons;
  final _random = Random();

  static const _foodIcons = [
    FontAwesomeIcons.utensils,
    FontAwesomeIcons.appleWhole,
    FontAwesomeIcons.mugHot,
    FontAwesomeIcons.bowlFood,
    FontAwesomeIcons.pizzaSlice,
    FontAwesomeIcons.drumstickBite,
    FontAwesomeIcons.iceCream,
    FontAwesomeIcons.carrot,
    FontAwesomeIcons.lemon,
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _icons = List.generate(_foodIcons.length, (i) {
      return _FloatingIcon(
        icon: _foodIcons[i],
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: 20 + _random.nextDouble() * 20,
        opacity: 0.06 + _random.nextDouble() * 0.09,
        speedMultiplier: 0.5 + _random.nextDouble() * 1.0,
        driftX: 10 + _random.nextDouble() * 20,
        driftY: 10 + _random.nextDouble() * 20,
        phase: _random.nextDouble() * 2 * pi,
      );
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final connectivityService = Get.find<ConnectivityService>();

    return Scaffold(
      body: AnimatedBuilder(
        animation: _gradientController,
        builder: (context, child) {
          final t = _gradientController.value;
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.0 + t * 0.5, -1.0 + t * 0.3),
                end: Alignment(1.0 - t * 0.5, 1.0 - t * 0.3),
                colors: const [
                  Color(0xFF000000),
                  Color(0xFF0A0A0A),
                  Color(0xFF111111),
                  Color(0xFF0A0A0A),
                ],
              ),
            ),
            child: child,
          );
        },
        child: Stack(
          children: [
            // Floating food icons
            AnimatedBuilder(
              animation: _floatController,
              builder: (context, _) {
                return Stack(
                  children: _icons.map((icon) {
                    final val = _floatController.value * 2 * pi * icon.speedMultiplier;
                    final dx = sin(val + icon.phase) * icon.driftX;
                    final dy = cos(val + icon.phase * 1.3) * icon.driftY;
                    final rotation = sin(val * 0.5 + icon.phase) * 0.15;

                    return Positioned(
                      left: icon.x * size.width + dx,
                      top: icon.y * size.height + dy,
                      child: Transform.rotate(
                        angle: rotation,
                        child: FaIcon(
                          icon.icon,
                          size: icon.size,
                          color: Colors.white.withValues(alpha: icon.opacity),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            // Content
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLarge,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 64,
                      color: AppColors.secondaryText,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No Internet Connection',
                      style: TextStyle(
                        fontFamily: FontManager.primaryFont,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'An internet connection is required to use THAL AI\'s features. Please check your connection and try again.',
                      style: TextStyle(
                        fontFamily: FontManager.primaryFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.secondaryText,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Obx(() => SizedBox(
                      width: double.infinity,
                      height: AppDimensions.buttonHeight,
                      child: OutlinedButton(
                        onPressed: connectivityService.isChecking.value
                            ? null
                            : () => connectivityService.retry(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF2B2B2B),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.borderRadius,
                            ),
                          ),
                          foregroundColor: Colors.white,
                        ),
                        child: connectivityService.isChecking.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Retry',
                                style: TextStyle(
                                  fontFamily: FontManager.primaryFont,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingIcon {
  final IconData icon;
  final double x;
  final double y;
  final double size;
  final double opacity;
  final double speedMultiplier;
  final double driftX;
  final double driftY;
  final double phase;

  _FloatingIcon({
    required this.icon,
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
    required this.speedMultiplier,
    required this.driftX,
    required this.driftY,
    required this.phase,
  });
}
