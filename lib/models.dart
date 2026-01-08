class MealEntry {
  final String description;
  final String image;
  final Nutrition nutrition;

  MealEntry({
    required this.description,
    required this.image,
    required this.nutrition,
  });

  factory MealEntry.create({
    required String description,
    required String image,
    required Nutrition nutrition,
  }) {
    return MealEntry(
      description: description,
      image: image,
      nutrition: nutrition,
    );
  }
}

class Nutrition {
  final String calories;
  final String carbohydrate;
  final String protein;
  final String fat;
  final String sugar;
  final String weight;

  Nutrition({
    required this.calories,
    required this.carbohydrate,
    required this.protein,
    required this.fat,
    required this.sugar,
    required this.weight,
  });
}