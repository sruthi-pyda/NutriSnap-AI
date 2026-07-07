import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thalai/app/views/home/riley_chatbot_page.dart';
import 'package:thalai/app/views/home/scan_your_thali_page.dart';

import '../../controllers/meal_controller.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/meal_analysis_loading_page.dart';
import '../profile/profile_page.dart';
import 'calendar_page.dart';
import 'meal_breakdown_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({Key? key}) : super(key: key);

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  // Your page widgets here
  final List<Widget> _pages = [
    ScanYourThaliPage(), // Dashboard
    CalendarPage(), // Calendar
    ProfilePage(), // Profile
    RileyChatbotPage(), // Riley AI
  ];

  void _onItemTapped(int index) {
    // Index 2 is the camera button - show bottom sheet instead of navigating
    if (index == 2) {
      _showImagePickerOptions();
      return;
    }
    // Adjust index for pages after camera button
    final pageIndex = index > 2 ? index - 1 : index;
    setState(() {
      _selectedIndex = pageIndex;
    });
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Scan Your Meal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose how you want to capture your meal',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildOptionButton(
                    icon: CupertinoIcons.camera_fill,
                    label: 'Camera',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildOptionButton(
                    icon: CupertinoIcons.photo_fill,
                    label: 'Gallery',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        _selectedImage = File(pickedFile.path);
        _uploadSelectedImage();
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _uploadSelectedImage() async {
    if (_selectedImage == null) return;

    final MealController mealController = Get.find<MealController>();

    // Create the analysis future
    final analysisFuture = mealController.analyzeImage(_selectedImage!);

    // Show loading page with the future
    Get.to(() => MealAnalysisLoadingPage(analysisFuture: analysisFuture));

    // Wait for analysis to complete
    await analysisFuture;

    // Navigate to breakdown page
    if (mealController.hasResult) {
      Get.off(
        () => ThalAIMealBreakdownPage(
          photoPath: _selectedImage!.path,
          onRetake: () {},
          onEdit: () {},
          onSaveMeal: () {},
        ),
      );
    }
  }

  // Get the correct currentIndex for the bottom nav (accounting for camera button)
  int get _navBarIndex {
    if (_selectedIndex >= 2) {
      return _selectedIndex + 1; // Skip camera button index
    }
    return _selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
        ),
        child: SizedBox(
          height: 87,
          child: BottomNavigationBar(
            backgroundColor: AppColors.background,
            type: BottomNavigationBarType.fixed,
            currentIndex: _navBarIndex,
            onTap: _onItemTapped,
            selectedItemColor: AppColors.primaryText,
            unselectedItemColor: AppColors.secondaryText,
            selectedFontSize: 12,
            showUnselectedLabels: false,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.square_grid_2x2),
                label: 'Dashboard',
              ),
              const BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.calendar),
                label: 'Calendar',
              ),
              // Center Camera Button
              const BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.camera),
                label: 'Scan',
              ),
              const BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.person),
                label: 'Profile',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.border,
                  ),
                  child: Image.asset(
                    'assets/icons/riley_icon.png',
                    width: Responsive.getResponsiveSize(context, 24, 26, 28),
                    height: Responsive.getResponsiveSize(context, 24, 26, 28),
                  ),
                ),
                label: 'Advisor',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
