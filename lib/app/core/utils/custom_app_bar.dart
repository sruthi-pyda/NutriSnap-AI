import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_dimensions.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final PreferredSizeWidget? bottom; // ← add this

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true, // back button optional
    this.bottom, // ← add this
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    double titleFontSize = Responsive.getResponsiveSize(context, 16, 18, 20);
    double iconSize = Responsive.getResponsiveSize(context, 22, 26, 30);

    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: titleFontSize,
        ),
      ),
      leading: !showBackButton
          ? IconButton(
        icon: Icon(Icons.arrow_back, size: iconSize),
        onPressed: () => Get.back(),
      )
          : null,
      actions: actions,
      bottom: bottom, // ← pass bottom here
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
      kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}
