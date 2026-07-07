enum ActivityLevel {
  low,
  moderate,
  high;

  static ActivityLevel fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return ActivityLevel.low;
      case 'moderate':
        return ActivityLevel.moderate;
      case 'high':
        return ActivityLevel.high;
      default:
        return ActivityLevel.moderate;
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.low:
        return 1.3;
      case ActivityLevel.moderate:
        return 1.5;
      case ActivityLevel.high:
        return 1.7;
    }
  }
}

enum FitnessGoal {
  lose,
  maintain,
  gain;

  static FitnessGoal fromString(String value) {
    switch (value.toLowerCase()) {
      case 'lose':
        return FitnessGoal.lose;
      case 'maintain':
        return FitnessGoal.maintain;
      case 'gain':
        return FitnessGoal.gain;
      default:
        return FitnessGoal.maintain;
    }
  }

  int get calorieAdjustment {
    switch (this) {
      case FitnessGoal.lose:
        return -500;
      case FitnessGoal.maintain:
        return 0;
      case FitnessGoal.gain:
        return 400; // 300-500 range, using 400
    }
  }
}

enum Gender {
  male,
  female;

  static Gender fromString(String value) {
    switch (value.toLowerCase()) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      default:
        return Gender.male;
    }
  }
}
