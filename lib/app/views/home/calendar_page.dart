import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import 'package:thalai/app/controllers/meal_controller.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/utils/meal_card.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final MealController mealController = Get.put(MealController());
  final ScrollController _scrollController = ScrollController();

  // Variables for month and dates
  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  late DateTime startDate;
  late int totalDays;
  late int todayIndex;

  @override
  void initState() {
    super.initState();

    // Initialize with current month
    selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _calculateDatesForMonth(selectedMonth);

    // Scroll to today's position after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToToday();
    });
  }

  // Add this method to calculate dates for selected month
  void _calculateDatesForMonth(DateTime month) {
    startDate = DateTime(month.year, month.month, 1);
    // Get last day of the month
    final lastDay = DateTime(month.year, month.month + 1, 0);
    totalDays = lastDay.day;

    // Calculate today's index if in current month
    final now = DateTime.now();
    if (month.year == now.year && month.month == now.month) {
      todayIndex = now.day - 1;
    } else {
      todayIndex = -1; // Not in this month
    }
  }

  // Add this method to generate month list
  // Replace the _generateMonthList() method with this
  List<DateTime> _generateMonthList() {
    final months = <DateTime>[];

    // Start from December 2025 and show next 12 months
    final startMonth = DateTime(2025, 12, 1);

    for (int i = 0; i < 12; i++) {
      months.add(DateTime(startMonth.year, startMonth.month + i, 1));
    }

    return months;
  }

  // Update scroll method
  void _scrollToToday() {
    if (todayIndex == -1) return; // Not in current month

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = Responsive.getResponsiveSize(context, 60, 70, 80);
    final horizontalPadding = Responsive.getResponsiveSize(
      context,
      AppDimensions.paddingSmall,
      AppDimensions.padding,
      AppDimensions.paddingLarge,
    );
    final itemMargin = screenWidth * 0.01;

    final totalItemWidth = itemWidth + (itemMargin * 2);
    final offset =
        (todayIndex * totalItemWidth) -
        (screenWidth / 2) +
        (itemWidth / 2) +
        horizontalPadding;

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(
        offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);
    final screenHeight = Responsive.getScreenHeight(context);

    // Responsive dimensions
    final calendarHeight = Responsive.getResponsiveSize(context, 100, 120, 140);
    final itemWidth = Responsive.getResponsiveSize(context, 60, 70, 80);
    final horizontalPadding = Responsive.getResponsiveSize(
      context,
      AppDimensions.paddingSmall,
      AppDimensions.padding,
      AppDimensions.paddingLarge,
    );
    final itemMargin = screenWidth * 0.01;
    final verticalMargin = screenHeight * 0.01;

    // Font sizes
    final dayFontSize = Responsive.getResponsiveSize(context, 12, 13, 14);
    final dateFontSize = Responsive.getResponsiveSize(context, 20, 22, 24);
    final monthFontSize = Responsive.getResponsiveSize(context, 12, 13, 14);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: "THAL AI",
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<DateTime>(
                value: selectedMonth,
                icon: Icon(Icons.arrow_drop_down, color: AppColors.primaryText),
                dropdownColor: AppColors.card,
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                items: _generateMonthList().map((DateTime month) {
                  return DropdownMenuItem<DateTime>(
                    value: month,
                    child: Text(
                      DateFormat.yMMMM().format(month),
                      style: TextStyle(color: AppColors.primaryText),
                    ),
                  );
                }).toList(),
                onChanged: (DateTime? newMonth) {
                  if (newMonth != null) {
                    setState(() {
                      selectedMonth = newMonth;
                      _calculateDatesForMonth(newMonth);
                    });

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        if (todayIndex >= 0) {
                          _scrollToToday();
                        } else {
                          _scrollController.jumpTo(0);
                        }
                      }
                    });
                  }
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Horizontal Calendar with Obx for selected date
          Obx(() {
            final selectedDate = mealController.selectedCalendarDate.value;

            return Container(
              height: calendarHeight,
              color: AppColors.background,
              child: ListView.builder(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                itemCount: totalDays,
                itemBuilder: (context, index) {
                  final date = startDate.add(Duration(days: index));
                  final isSelected = _isSameDay(date, selectedDate);
                  final isToday = _isSameDay(date, DateTime.now());

                  return GestureDetector(
                    onTap: () {
                      mealController.loadMealsForDate(date);
                    },
                    child: Container(
                      width: itemWidth,
                      margin: EdgeInsets.symmetric(
                        horizontal: itemMargin,
                        vertical: verticalMargin,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : AppColors.card,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadius,
                        ),
                        border: isToday && !isSelected
                            ? Border.all(color: AppColors.divider, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat.E().format(date),
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.background
                                  : AppColors.secondaryText,
                              fontSize: dayFontSize,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.005),
                          Text(
                            DateFormat.d().format(date),
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.background
                                  : AppColors.primaryText,
                              fontSize: dateFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            DateFormat.MMM().format(date),
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.background
                                  : AppColors.secondaryText,
                              fontSize: monthFontSize,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),

          // Divider
          Container(
            height: 1,
            color: AppColors.divider,
            margin: EdgeInsets.symmetric(vertical: AppDimensions.paddingSmall),
          ),

          // Meals List with separate Obx
          Expanded(
            child: Obx(() {
              if (mealController.isLoadingMeals.value) {
                return Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                );
              }

              if (mealController.selectedDateMeals.isEmpty) {
                return _buildEmptyState(context);
              }

              return ListView.builder(
                padding: EdgeInsets.all(AppDimensions.paddingSmall),
                itemCount: mealController.selectedDateMeals.length,
                itemBuilder: (context, index) {
                  return MealCard(
                    meal: mealController.selectedDateMeals[index],
                    onTap: () {
                      // Handle meal card tap - navigate to detail page
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Obx(() {
      final selectedDate = mealController.selectedCalendarDate.value;

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_outlined,
              size: Responsive.getResponsiveSize(context, 64, 80, 96),
              color: AppColors.secondaryText,
            ),
            SizedBox(height: AppDimensions.paddingSmall),
            Text(
              'No meals logged for this day',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: Responsive.getResponsiveSize(context, 16, 18, 20),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: AppDimensions.paddingSmall / 2),
            Text(
              DateFormat.yMMMMd().format(selectedDate),
              style: TextStyle(
                color: AppColors.placeholderText,
                fontSize: Responsive.getResponsiveSize(context, 14, 15, 16),
              ),
            ),
          ],
        ),
      );
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
