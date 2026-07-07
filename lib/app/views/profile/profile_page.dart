import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/controllers/profile_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/meal_controller.dart';
import '../../controllers/nutrition_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../controllers/register_controller.dart';
import '../../controllers/riley_controller.dart';
import '../../services/account_deletion_service.dart';
import '../../services/apple_auth_service.dart';
import '../../services/email_auth_service.dart';
import '../../services/google_auth_service.dart';
import '../../services/profile_storage_service.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../services/google_auth_wrapper.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Profile"),
      ),
      body: SafeArea(
        child: Obx(
          () => controller.isLoading.value
              ? const Center(child: CupertinoActivityIndicator())
              : controller.error.value.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.error.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => controller.refreshData(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.getResponsiveSize(
                      context,
                      14,
                      16,
                      16,
                    ),
                    vertical: Responsive.getResponsiveSize(context, 14, 16, 16),
                  ),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      // Profile Picture
                      CircleAvatar(
                        radius: Responsive.getResponsiveSize(
                          context,
                          50,
                          60,
                          70,
                        ),
                        backgroundColor: const Color(0xFF2B2B2B),
                        backgroundImage:
                            controller.profileImageUrl.value.isNotEmpty
                            ? CachedNetworkImageProvider(
                                controller.profileImageUrl.value,
                              )
                            : null,
                        child: controller.profileImageUrl.value.isEmpty
                            ? Icon(
                                CupertinoIcons.person_fill,
                                size: Responsive.getResponsiveSize(
                                  context,
                                  40,
                                  50,
                                  60,
                                ),
                                color: Colors.white54,
                              )
                            : null,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          16,
                          20,
                          24,
                        ),
                      ),

                      // User Name
                      Text(
                        controller.userName.value,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.getResponsiveSize(
                            context,
                            22,
                            26,
                            30,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(context, 6, 8, 10),
                      ),

                      // User Email
                      Text(
                        controller.userEmail.value,
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: Responsive.getResponsiveSize(
                            context,
                            14,
                            16,
                            18,
                          ),
                        ),
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          12,
                          14,
                          16,
                        ),
                      ),

                      // Personal Details Section
                      _sectionHeader(context, "Personal Details"),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          12,
                          14,
                          16,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.arrow_up_down,
                        label: "Height",
                        value: controller.height.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.gauge,
                        label: "Weight",
                        value: controller.weight.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.calendar,
                        label: "Age",
                        value: controller.age.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.person,
                        label: "Gender",
                        value: controller.gender.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          24,
                          30,
                          36,
                        ),
                      ),

                      // Preferences Section
                      _sectionHeader(context, "Preferences"),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          12,
                          14,
                          16,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.square_list,
                        label: "Meal Preference",
                        value: controller.dietPreference.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.bolt,
                        label: "Activity Level",
                        value: controller.activityLevel.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          10,
                          12,
                          14,
                        ),
                      ),

                      _detailCard(
                        context,
                        icon: CupertinoIcons.flag,
                        label: "Goal",
                        value: controller.goal.value,
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          30,
                          36,
                          42,
                        ),
                      ),

                      // Actions card
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF161616),
                          borderRadius: BorderRadius.circular(
                            Responsive.getResponsiveSize(context, 14, 16, 16),
                          ),
                          border: Border.all(
                            color: const Color(0xFF2B2B2B),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Edit Profile
                            _actionTile(
                              context,
                              icon: CupertinoIcons.pencil,
                              label: 'Edit Profile',
                              onTap: () =>
                                  _showEditProfileSheet(context, controller),
                              showChevron: true,
                            ),
                            const Divider(
                              height: 1,
                              color: Color(0xFF2B2B2B),
                              indent: 52,
                            ),
                            // Help & Feedback
                            _actionTile(
                              context,
                              icon: CupertinoIcons.mail,
                              label: 'Help & Feedback',
                              onTap: () => _launchHelpEmail(),
                              showChevron: true,
                            ),
                            const Divider(
                              height: 1,
                              color: Color(0xFF2B2B2B),
                              indent: 52,
                            ),
                            // Logout
                            _actionTile(
                              context,
                              icon: Icons.logout,
                              label: 'Logout',
                              textColor: const Color(0xFFFF6B6B),
                              onTap: () async {
                                try {
                                  final user =
                                      FirebaseAuth.instance.currentUser;

                                  if (user != null) {
                                    bool isGoogleUser = user.providerData.any(
                                      (info) =>
                                          info.providerId == 'google.com',
                                    );
                                    bool isAppleUser = user.providerData.any(
                                      (info) =>
                                          info.providerId == 'apple.com',
                                    );

                                    if (isGoogleUser) {
                                      await GoogleSignInService.signOut();
                                    } else if (isAppleUser) {
                                      await AppleSignInService.signOut();
                                    } else {
                                      await EmailAuthService.signOut();
                                    }
                                  }

                                  await ProfileStorageService().clearProfile();

                                  Get.delete<MealController>(force: true);
                                  Get.delete<HomeController>(force: true);
                                  Get.delete<ProfileController>(force: true);
                                  Get.delete<NutritionController>(
                                      force: true);
                                  Get.delete<OnboardingController>(
                                      force: true);
                                  Get.delete<RegisterController>(
                                      force: true);
                                  Get.delete<RileyController>(force: true);

                                  SnackbarHelper.success(
                                      'Logged out successfully');
                                  Get.offAll(
                                      () => const GoogleAuthWrapper());
                                } catch (e) {
                                  debugPrint('Sign out error: $e');
                                  SnackbarHelper.error(
                                      'Unable to sign out. Please try again.');
                                }
                              },
                            ),
                            const Divider(
                              height: 1,
                              color: Color(0xFF2B2B2B),
                              indent: 52,
                            ),
                            // Delete Account
                            _actionTile(
                              context,
                              icon: CupertinoIcons.delete,
                              label: 'Delete Account',
                              textColor: const Color(0xFF888888),
                              onTap: () =>
                                  _showDeleteAccountDialog(context),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          14,
                          16,
                          16,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _launchHelpEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'thalaicontact@gmail.com',
      query: 'subject=THAL AI - Help & Feedback',
    );
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        SnackbarHelper.error('Could not open email app');
      }
    } catch (e) {
      SnackbarHelper.error('Failed to open email app');
    }
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color textColor = Colors.white,
    bool showChevron = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          Responsive.getResponsiveSize(context, 14, 16, 16),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.getResponsiveSize(context, 16, 18, 20),
            vertical: Responsive.getResponsiveSize(context, 14, 16, 18),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: textColor.withValues(alpha: 0.7),
                size: Responsive.getResponsiveSize(context, 18, 20, 22),
              ),
              SizedBox(
                  width: Responsive.getResponsiveSize(context, 12, 14, 16)),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize:
                        Responsive.getResponsiveSize(context, 15, 16, 17),
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              if (showChevron)
                Icon(
                  CupertinoIcons.chevron_right,
                  color: const Color(0xFF555555),
                  size: Responsive.getResponsiveSize(context, 16, 18, 20),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: Responsive.getResponsiveSize(context, 16, 18, 20),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _detailCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.getResponsiveSize(context, 16, 18, 20),
        vertical: Responsive.getResponsiveSize(context, 14, 16, 18),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(
          Responsive.getResponsiveSize(context, 12, 14, 16),
        ),
        border: Border.all(color: const Color(0xFF2B2B2B), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white70,
            size: Responsive.getResponsiveSize(context, 18, 20, 22),
          ),
          SizedBox(width: Responsive.getResponsiveSize(context, 12, 14, 16)),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.getResponsiveSize(context, 14, 15, 16),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: Responsive.getResponsiveSize(context, 14, 15, 16),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(
    BuildContext context,
    ProfileController controller,
  ) async {
    // Fetch raw data for editing
    final rawData = await controller.getRawProfileData();
    if (rawData == null) {
      SnackbarHelper.error('Failed to load profile data');
      return;
    }

    // Initialize controllers with current values
    final ageController = TextEditingController(
      text: rawData['age']?.toString() ?? '',
    );
    final heightController = TextEditingController(
      text: rawData['height']?.toString() ?? '',
    );
    final weightController = TextEditingController(
      text: rawData['weight']?.toString() ?? '',
    );

    // Current selections
    String selectedGender =
        rawData['gender']?.toString().toLowerCase() ?? 'male';
    String selectedActivityLevel =
        rawData['activityLevel']?.toString().toLowerCase() ?? 'moderate';
    String selectedDietPreference =
        rawData['dietPreference']?.toString().toLowerCase() ?? 'veg';
    String selectedGoal =
        rawData['goal']?.toString().toLowerCase() ?? 'maintain';

    final isSaving = false.obs;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Color(0xFF121212),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        CupertinoIcons.xmark,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: Color(0xFF2B2B2B), height: 1),

              // Form fields
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Personal Details Section
                      const Text(
                        'Personal Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Age
                      _buildTextField(
                        controller: ageController,
                        label: 'Age',
                        suffix: 'years',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),

                      // Height
                      _buildTextField(
                        controller: heightController,
                        label: 'Height',
                        suffix: 'cm',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Weight
                      _buildTextField(
                        controller: weightController,
                        label: 'Weight',
                        suffix: 'kg',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Gender
                      _buildDropdown(
                        label: 'Gender',
                        value: selectedGender,
                        items: const ['male', 'female'],
                        displayLabels: const {
                          'male': 'Male',
                          'female': 'Female',
                        },
                        onChanged: (value) {
                          setState(() => selectedGender = value!);
                        },
                      ),

                      const SizedBox(height: 24),

                      // Preferences Section
                      const Text(
                        'Preferences',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Activity Level
                      _buildDropdown(
                        label: 'Activity Level',
                        value: selectedActivityLevel,
                        items: const ['low', 'moderate', 'high'],
                        displayLabels: const {
                          'low': 'Low',
                          'moderate': 'Moderate',
                          'high': 'High',
                        },
                        onChanged: (value) {
                          setState(() => selectedActivityLevel = value!);
                        },
                      ),
                      const SizedBox(height: 12),

                      // Diet Preference
                      _buildDropdown(
                        label: 'Diet Preference',
                        value: selectedDietPreference,
                        items: const ['veg', 'nonveg', 'eggetarian'],
                        displayLabels: const {
                          'veg': 'Vegetarian',
                          'nonveg': 'Non-Vegetarian',
                          'eggetarian': 'Eggetarian',
                        },
                        onChanged: (value) {
                          setState(() => selectedDietPreference = value!);
                        },
                      ),
                      const SizedBox(height: 12),

                      // Goal
                      _buildDropdown(
                        label: 'Fitness Goal',
                        value: selectedGoal,
                        items: const ['lose', 'maintain', 'gain'],
                        displayLabels: const {
                          'lose': 'Lose Weight',
                          'maintain': 'Maintain Weight',
                          'gain': 'Gain Weight',
                        },
                        onChanged: (value) {
                          setState(() => selectedGoal = value!);
                        },
                      ),

                      const SizedBox(height: 32),

                      // Save Button
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isSaving.value
                                ? null
                                : () async {
                                    // Validate inputs
                                    final age = int.tryParse(
                                      ageController.text,
                                    );
                                    final height = double.tryParse(
                                      heightController.text,
                                    );
                                    final weight = double.tryParse(
                                      weightController.text,
                                    );

                                    if (age == null || age < 10 || age > 120) {
                                      SnackbarHelper.error(
                                        'Please enter a valid age (10-120)',
                                      );
                                      return;
                                    }
                                    if (height == null ||
                                        height < 50 ||
                                        height > 300) {
                                      SnackbarHelper.error(
                                        'Please enter a valid height (50-300 cm)',
                                      );
                                      return;
                                    }
                                    if (weight == null ||
                                        weight < 20 ||
                                        weight > 500) {
                                      SnackbarHelper.error(
                                        'Please enter a valid weight (20-500 kg)',
                                      );
                                      return;
                                    }

                                    isSaving.value = true;

                                    final success = await controller
                                        .updateProfile(
                                          newAge: age,
                                          newGender: selectedGender,
                                          newWeight: weight,
                                          newHeight: height,
                                          newActivityLevel:
                                              selectedActivityLevel,
                                          newDietPreference:
                                              selectedDietPreference,
                                          newGoal: selectedGoal,
                                        );

                                    isSaving.value = false;

                                    if (success) {
                                      Get.back();
                                      SnackbarHelper.success(
                                        'Profile updated successfully',
                                      );
                                    } else {
                                      SnackbarHelper.error(
                                        'Failed to update profile',
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryText,
                              foregroundColor: AppColors.background,
                              disabledBackgroundColor: Colors.grey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isSaving.value
                                ? const CupertinoActivityIndicator(
                                    color: Colors.black,
                                  )
                                : const Text(
                                    'Save Changes',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String suffix,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        suffixText: suffix,
        suffixStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24, width: 1),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Map<String, String> displayLabels,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24, width: 1),
        ),
      ),
      dropdownColor: const Color(0xFF1A1A1A),
      style: const TextStyle(color: Colors.white, fontSize: 16),
      icon: const Icon(
        CupertinoIcons.chevron_down,
        color: Colors.white54,
        size: 18,
      ),
      borderRadius: BorderRadius.circular(12),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(displayLabels[item] ?? item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final provider = AccountDeletionService.getAuthProvider();
    final isEmailUser = provider == 'password';
    final passwordController = TextEditingController();
    final isDeleting = false.obs;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle,
              color: Colors.red,
              size: Responsive.getResponsiveSize(context, 24, 26, 28),
            ),
            SizedBox(width: Responsive.getResponsiveSize(context, 10, 12, 14)),
            const Flexible(
              child: Text(
                'Delete Account',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This action cannot be undone. All of your data will be permanently deleted:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _buildDeleteListItem(context, 'Profile information'),
              _buildDeleteListItem(context, 'Meal logs and history'),
              _buildDeleteListItem(context, 'Usage data and analytics'),
              if (isEmailUser) ...[
                const SizedBox(height: 20),
                const Text(
                  'Enter your password to confirm:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF0D0D0D),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.red, width: 1),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              passwordController.dispose();
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          Obx(
            () => TextButton(
              onPressed: isDeleting.value
                  ? null
                  : () async {
                      await _performAccountDeletion(
                        dialogContext,
                        isEmailUser ? passwordController.text : null,
                        isDeleting,
                      );
                      passwordController.dispose();
                    },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: isDeleting.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CupertinoActivityIndicator(
                        color: Colors.red,
                        radius: 8,
                      ),
                    )
                  : const Text(
                      'Delete',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteListItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.xmark_circle_fill,
            color: Colors.red.shade400,
            size: Responsive.getResponsiveSize(context, 16, 18, 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performAccountDeletion(
    BuildContext dialogContext,
    String? password,
    RxBool isDeleting,
  ) async {
    try {
      isDeleting.value = true;

      // Step 1: Re-authenticate
      await AccountDeletionService.reauthenticate(password: password);

      // Step 2: Delete account data
      await AccountDeletionService.deleteAccount();

      // Step 3: Clear local data
      await ProfileStorageService().clearProfile();

      // Step 4: Delete all GetX controllers
      Get.delete<MealController>(force: true);
      Get.delete<HomeController>(force: true);
      Get.delete<ProfileController>(force: true);
      Get.delete<NutritionController>(force: true);
      Get.delete<OnboardingController>(force: true);
      Get.delete<RegisterController>(force: true);
      Get.delete<RileyController>(force: true);

      // Close dialog
      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }

      // Step 6: Navigate to auth wrapper
      Get.offAll(() => const GoogleAuthWrapper());

      SnackbarHelper.success('Account deleted successfully');
    } catch (e) {
      isDeleting.value = false;

      if (kDebugMode) {
        print('Account deletion error: $e');
      }

      String errorMessage = 'Failed to delete account.';
      if (e is FirebaseAuthException) {
        if (e.code == 'wrong-password') {
          errorMessage = 'Incorrect password. Please try again.';
        } else if (e.code == 'requires-recent-login') {
          errorMessage =
              'Please sign out and sign in again, then try deleting your account.';
        } else {
          errorMessage = e.message ?? errorMessage;
        }
      } else if (e is Exception) {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      }

      SnackbarHelper.error(errorMessage);
    }
  }
}
