class Macros {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  Macros({required this.calories, required this.protein, required this.carbs, required this.fat});
}

class MacrosCalculator {
  static Macros calculate(int age, double height, double weight, String gender, String activityLevel, String goal) {
    double bmr = _calculateBMR(age, height, weight, gender);
    double tdee = _calculateTDEE(bmr, activityLevel);
    double calorieGoal = _calculateCalorieGoal(tdee, goal);

    // Standard macro split: 40% protein, 30% carbs, 30% fat
    double protein = (calorieGoal * 0.40) / 4;
    double carbs = (calorieGoal * 0.30) / 4;
    double fat = (calorieGoal * 0.30) / 9;

    return Macros(calories: calorieGoal, protein: protein, carbs: carbs, fat: fat);
  }

  static double _calculateBMR(int age, double height, double weight, String gender) {
    if (gender == 'Male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  static double _calculateTDEE(double bmr, String activityLevel) {
    switch (activityLevel) {
      case 'Sedentary':
        return bmr * 1.2;
      case 'Lightly Active':
        return bmr * 1.375;
      case 'Moderately Active':
        return bmr * 1.55;
      case 'Very Active':
        return bmr * 1.725;
      case 'Extra Active':
        return bmr * 1.9;
      default:
        return bmr * 1.2;
    }
  }

  static double _calculateCalorieGoal(double tdee, String goal) {
    switch (goal) {
      case 'Lose Weight':
        return tdee - 500;
      case 'Maintain Weight':
        return tdee;
      case 'Gain Weight':
        return tdee + 500;
      default:
        return tdee;
    }
  }
}
