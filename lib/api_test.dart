import 'package:dotenv/dotenv.dart';
import 'dart:async';
import 'dart:io';
import 'fat_secret_service.dart';

Future<void> main() async {
  final dotEnv = DotEnv()..load();
  final nlpUrl = dotEnv['FATSECRET_NLP_URL']!;
  final imageUrl = dotEnv['FATSECRET_IMAGE_URL']!;
  final token = await getAccessToken(dotEnv);

  final meals = [
    {
      'path': 'lib/assets/meal1_1.jpeg',
      'description': 'Veggie soup',
    },
    {
      'path': 'lib/assets/meal2_1.jpg',
      'description': 'Oven veggies',
    },
    {
      'path': 'lib/assets/meal3_1.jpeg',
      'description': 'Thit Kho',
    },
    {
      'path': 'lib/assets/meal4_1.jpg',
      'description': 'Veggie Spagetthi Bolognese',
    },
    {
      'path': 'lib/assets/meal5_1.jpeg',
      'description': 'Lasagne',
    },
    {
      'path': 'lib/assets/meal6_1.jpg',
      'description': 'Käsespätzle',
    },
  ];

  for (final meal in meals) {
    final path = meal['path']!;
    final description = meal['description']!;
    print('Description: $description');
    print('Image: $path');

    try {
      final nlpResponse = await analyzeMealText(nlpUrl, token, description);
      final nlpNutrition = extractNutrition(nlpResponse);
      print('NLP API result:');
      if (nlpNutrition != null) {
        printNutrition(nlpNutrition);
      } else {
        print('No nutritional data available.');
      }
    } catch (error) {
      print('NLP API error: $error');
    }

    try {
      final imageFile = File(path);
      final imageResponse = await analyzeMealImage(imageUrl, token, imageFile);
      final imageNutrition = extractNutrition(imageResponse);
      print('Image API result:');
      if (imageNutrition != null) {
        printNutrition(imageNutrition);
      } else {
        print('No nutritional data available.');
      }
    } catch (error) {
      print('Image API error: $error');
    }
  }
}

void printNutrition(Map<String, dynamic> nutrition) {
  print('Food: ${nutrition['food_name']}');
  print('Calories: ${nutrition['calories']}');
  print('Protein: ${nutrition['protein']}g');
  print('Carbs: ${nutrition['carbohydrate']}g');
  print('Fat: ${nutrition['fat']}g');
  print('Sugar: ${nutrition['sugar']}g');
  print('Weight: ${nutrition['weight']}g');
}
