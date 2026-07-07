import 'package:flutter/material.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';

class CustomButtonPrimary extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color foregroundColor;
  final Color borderColor;
  final double borderWidth;

  const CustomButtonPrimary({
    Key? key,
    required this.onPressed,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    this.foregroundColor = Colors.white,
    this.borderColor = const Color(0xFF2B2B2B),
    this.borderWidth = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: borderColor,
          width: borderWidth,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.borderRadius)),
        padding: padding,
        foregroundColor: foregroundColor,
      ),
      child: child,
    );
  }
}
