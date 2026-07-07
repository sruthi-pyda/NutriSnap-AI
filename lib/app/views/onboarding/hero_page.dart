import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/views/authentication/login_page.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/font_manager.dart';

class HeroPage extends StatefulWidget {
  const HeroPage({super.key});

  @override
  State<HeroPage> createState() => _HeroPageState();
}

class _HeroPageState extends State<HeroPage> {
  bool _showLogin = false;

  @override
  Widget build(BuildContext context) {

    if (_showLogin) {
      return const LoginPage();
    }

    final screenWidth = Responsive.getScreenWidth(context);
    final screenHeight = Responsive.getScreenHeight(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.5,
              child: Image.asset(
                'assets/images/thalai_image.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'T H A L  A I',
                      style: TextStyle(
                        fontFamily: FontManager.primaryFont,
                        fontSize: Responsive.getResponsiveSize(
                          context,
                          28,
                          36,
                          44,
                        ),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 5,
                        color: AppColors.primaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 12, 16, 20),
                    ),
                    SizedBox(
                      width: screenWidth * 0.7,
                      child: Text(
                        'Every Thali Counts. So Does Your Health.',
                        style: TextStyle(
                          fontFamily: FontManager.primaryFont,
                          fontSize: Responsive.getResponsiveSize(
                            context,
                            12,
                            13.5,
                            15,
                          ),
                          fontWeight: FontWeight.w400,
                          color: AppColors.secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 24, 32, 40),
                    ),
                    CupertinoButton.filled(
                      color: AppColors.primaryText,
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.getResponsiveSize(
                          context,
                          24,
                          36,
                          48,
                        ),
                        vertical: Responsive.getResponsiveSize(
                          context,
                          12,
                          16,
                          20,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.borderRadius,
                      ),
                      child: Text(
                        'Get Started ›',
                        style: TextStyle(
                          color: AppColors.background,
                          fontFamily: FontManager.primaryFont,
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.getResponsiveSize(
                            context,
                            14,
                            16,
                            18,
                          ),
                        ),
                      ),
                      onPressed: () {
                        // Get.offAllNamed('/login');
                        // Navigator.of(context).push(
                        //   MaterialPageRoute(
                        //     builder: (_) => const LoginPage(),
                        //   ),
                        // );
                        setState(() {
                          _showLogin = true;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
