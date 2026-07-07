import 'package:cloud_firestore/cloud_firestore.dart';

class MealOutput {
  final String description;
  final List<MealItem> items;
  final MealTotals totals;
  final String suggestion;
  final List<Citation> citations;

  MealOutput({
    required this.description,
    required this.items,
    required this.totals,
    required this.suggestion,
    required this.citations,
  });

  factory MealOutput.fromJson(Map<String, dynamic> json) {
    final output = json['output'] as Map<String, dynamic>? ?? {};
    final itemsList = output['items'] as List<dynamic>? ?? [];
    final totalsMap = output['totals'] as Map<String, dynamic>? ?? {};
    final citationsList = output['citations'] as List<dynamic>? ?? [];

    return MealOutput(
      description: output['description']?.toString() ?? '',
      suggestion: (output['health_suggestion'] ?? output['suggestion'])?.toString() ?? '',
      items: itemsList
          .whereType<Map<String, dynamic>>()
          .map((i) => MealItem.fromJson(i))
          .toList(),
      totals: MealTotals.fromJson(totalsMap),
      citations: citationsList
          .whereType<Map<String, dynamic>>()
          .map((c) => Citation.fromJson(c))
          .toList(),
    );
  }
}

class Citation {
  final String source;
  final String url;

  Citation({required this.source, required this.url});

  factory Citation.fromJson(Map<String, dynamic> json) => Citation(
    source: json['source']?.toString() ?? '',
    url: json['url']?.toString() ?? '',
  );
}

class MealItem {
  final String name;
  final int grams;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;

  MealItem({
    required this.name,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  factory MealItem.fromJson(Map<String, dynamic> json) => MealItem(
    name: json['name']?.toString() ?? 'Unknown',
    grams: (json['grams'] as num?)?.toInt() ?? 0,
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    protein: (json['protein'] as num?)?.toInt() ?? 0,
    carbs: (json['carbs'] as num?)?.toInt() ?? 0,
    fats: (json['fats'] as num?)?.toInt() ?? 0,
  );
}

class MealTotals {
  final int calories;
  final int protein;
  final int carbs;
  final int fats;

  MealTotals({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  factory MealTotals.fromJson(Map<String, dynamic> json) => MealTotals(
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    protein: (json['protein'] as num?)?.toInt() ?? 0,
    carbs: (json['carbs'] as num?)?.toInt() ?? 0,
    fats: (json['fats'] as num?)?.toInt() ?? 0,
  );
}

class MealLog {
  final String id;
  final DateTime timestamp;
  final String imagePath;
  final String description;
  final String suggestion;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final List<MealItem> items;

  MealLog({
    required this.id,
    required this.timestamp,
    required this.imagePath,
    required this.description,
    required this.suggestion,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.items,
  });

  factory MealLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return MealLog(
      id: doc.id,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imagePath: data['imagePath'] ?? '',
      description: data['description'] ?? '',
      suggestion: data['suggestion'] ?? '',
      totalCalories: (data['totalCalories'] ?? 0).toDouble(),
      totalProtein: (data['totalProtein'] ?? 0).toDouble(),
      totalCarbs: (data['totalCarbs'] ?? 0).toDouble(),
      totalFat: (data['totalFat'] ?? 0).toDouble(),
      items: (data['items'] as List<dynamic>?)
          ?.map((item) => MealItem.fromJson(item as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': Timestamp.fromDate(timestamp),
      'imagePath': imagePath,
      'description': description,
      'suggestion': suggestion,
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'items': items.map((item) => {
        'name': item.name,
        'grams': item.grams,
        'calories': item.calories,
        'protein': item.protein,
        'carbs': item.carbs,
        'fats': item.fats,
      }).toList(),
    };
  }
}