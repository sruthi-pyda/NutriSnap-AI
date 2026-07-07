class UserProfile {
  final String name;
  final int age;
  final String gender;
  final num weight;
  final num height;
  final String activityLevel;
  final String dietPreference;
  final String goal;
  final num? targetWeight;

  UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.weight,
    required this.height,
    required this.activityLevel,
    required this.dietPreference,
    required this.goal,
    this.targetWeight,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'weight': weight,
      'height': height,
      'activityLevel': activityLevel,
      'dietPreference': dietPreference,
      'goal': goal,
      'targetWeight': targetWeight,
    };
  }

  // Create from JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      weight: json['weight'] ?? 0,
      height: json['height'] ?? 0,
      activityLevel: json['activityLevel'] ?? '',
      dietPreference: json['dietPreference'] ?? '',
      goal: json['goal'] ?? '',
      targetWeight: json['targetWeight'],
    );
  }

  // Convert to API format for chatbot
  Map<String, dynamic> toApiFormat() {
    // Convert diet preference to match API format
    String dietRestrictions = _convertDietPreference(dietPreference);

    // Convert goal to match API format
    String apiGoal = _convertGoal(goal);

    return {
      'name': name,
      'age': age,
      'gender': gender.toLowerCase(),
      'weight': weight,
      'height': height,
      'weightUnit': 'kg',
      'heightUnit': 'cm',
      'activityLevel': activityLevel.toLowerCase(),
      'dietaryRestrictions': [dietRestrictions],
      'goal': apiGoal,
      if (targetWeight != null) 'targetWeight': targetWeight,
    };
  }

  String _convertDietPreference(String pref) {
    switch (pref.toLowerCase()) {
      case 'veg':
        return 'vegetarian';
      case 'nonveg':
        return 'non-vegetarian';
      case 'eggetarian':
        return 'eggetarian';
      default:
        return 'none';
    }
  }

  String _convertGoal(String goalValue) {
    switch (goalValue.toLowerCase()) {
      case 'lose':
        return 'weight_loss';
      case 'gain':
        return 'weight_gain';
      case 'maintain':
        return 'maintenance';
      default:
        return 'maintenance';
    }
  }
}
