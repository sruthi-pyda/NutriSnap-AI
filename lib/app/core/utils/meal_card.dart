import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:thalai/app/core/theme/app_colors.dart';

import '../constants/app_dimensions.dart';

class MealCard extends StatelessWidget {
  final Map<String, dynamic> meal;
  final VoidCallback? onTap;

  const MealCard({
    Key? key,
    required this.meal,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);
    final isSmallScreen = screenWidth < 600;

    final imagePath = meal['imagePath'] ?? '';
    final hasImage = imagePath.isNotEmpty;
    final totalCalories = meal['totalCalories'] ?? 0;
    final totalProtein = meal['totalProtein'] ?? 0;
    final totalCarbs = meal['totalCarbs'] ?? 0;
    final totalFat = meal['totalFat'] ?? 0;
    final description = meal['description'] ?? 'No description';
    final timestamp = meal['timestamp'];

    // Format time
    String timeText = '';
    if (timestamp != null) {
      try {
        final DateTime dateTime = timestamp.toDate();
        timeText = DateFormat.jm().format(dateTime);
      } catch (e) {
        timeText = 'Unknown time';
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: AppDimensions.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            if (hasImage)
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppDimensions.borderRadius),
                  topRight: Radius.circular(AppDimensions.borderRadius),
                ),
                child: Container(
                  height: isSmallScreen ? 180 : 220,
                  width: double.infinity,
                  color: AppColors.background,
                  child: File(imagePath).existsSync()
                      ? Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                      : _buildImagePlaceholder(),
                ),
              ),

            // Content Section
            Padding(
              padding: EdgeInsets.all(AppDimensions.paddingSmall),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time and Calories Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: AppColors.secondaryText,
                          ),
                          SizedBox(width: 6),
                          Text(
                            timeText,
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: isSmallScreen ? 13 : 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$totalCalories kcal',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: isSmallScreen ? 13 : 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12),

                  // Description
                  Text(
                    description,
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: isSmallScreen ? 15 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 12),

                  // Macros Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildMacroItem(
                          context,
                          'Protein',
                          '${totalProtein}g',
                          Icons.fitness_center,
                          isSmallScreen,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.divider,
                      ),
                      Expanded(
                        child: _buildMacroItem(
                          context,
                          'Carbs',
                          '${totalCarbs}g',
                          Icons.grass,
                          isSmallScreen,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.divider,
                      ),
                      Expanded(
                        child: _buildMacroItem(
                          context,
                          'Fat',
                          '${totalFat}g',
                          Icons.water_drop,
                          isSmallScreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 48,
          color: AppColors.secondaryText,
        ),
      ),
    );
  }

  Widget _buildMacroItem(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      bool isSmallScreen,
      ) {
    return Column(
      children: [
        Icon(
          icon,
          size: isSmallScreen ? 18 : 20,
          color: AppColors.accent,
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: isSmallScreen ? 14 : 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: isSmallScreen ? 11 : 12,
          ),
        ),
      ],
    );
  }
}
