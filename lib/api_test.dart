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
      'path': 'lib/assets/meal1_1.jpg',
      'description': ' 40g carrots, 60g Brokkoli, 80g pasta, 10g Petersilie, 20g spring onions, 30g Zwiebel, 260g water, 1 TS Olive oil, salt & pepper',
    },
    {
      'path': 'lib/assets/meal2_1.jpg',
      'description': 'Thit Kho - 1 portion: 100g Pork, 200g rice, 40g cucumber, 30g kohlrabi, 30g zuccchini',
    },
    {
      'path': 'lib/assets/meal3_1.jpg',
      'description': 'Oven veggies and salmon - 1 portion: 40g carrots, 1 spoon olive oil, 40g Aubergine, 70g sprouts, 120g potatoes, 80g salmon',
    },
    {
      'path': 'lib/assets/meal4_1.jpg',
      'description': 'Potaoes and quark - 1 portion: 250g Potatoes, 200g Quark (150g quark 1.5% fat, 25g cucumber, 10g onion, 10g paprika, 5g Schnittlauch, Salt&Pepper, Herbs), 2 EL Leinöl',
    },
    {
      'path': 'lib/assets/meal5_1.jpg',
      'description': '1 portion with 285g: 150g Spätzle, 50g Bergkäse, 50g Zwiebeln, 20g Saurerrahm, 15g Butter, Salt&Pepper',
    },
    {
      'path': 'lib/assets/meal1_2.jpg',
      'description': ' 40g carrots, 60g Brokkoli, 80g pasta, 10g Petersilie, 20g spring onions, 30g Zwiebel, 260g water, 1 TS Olive oil, salt & pepper',
    },
    {
      'path': 'lib/assets/meal2_2.jpg',
      'description': 'Thit Kho - 1 portion: 100g Pork, 200g rice, 40g cucumber, 30g kohlrabi, 30g zuccchini',
    },
    {
      'path': 'lib/assets/meal3_2.jpg',
      'description': 'Oven veggies and salmon - 1 portion: 40g carrots, 1 spoon olive oil, 40g Aubergine, 70g sprouts, 120g potatoes, 80g salmon',
    },
    {
      'path': 'lib/assets/meal4_2.jpg',
      'description': 'Potaoes and quark - 1 portion: 250g Potatoes, 200g Quark (150g quark 1.5% fat, 25g cucumber, 10g onion, 10g paprika, 5g Schnittlauch, Salt&Pepper, Herbs), 2 EL Leinöl',
    },
    {
      'path': 'lib/assets/meal5_2.jpg',
      'description': '1 portion with 285g: 150g Spätzle, 50g Bergkäse, 50g Zwiebeln, 20g Saurerrahm, 15g Butter, Salt&Pepper',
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
  print('Food: ${nutrition['food_name']} /');
  print(' ${nutrition['calories']} calories');
  print('${nutrition['protein']}g protein');
  print('${nutrition['carbohydrate']}g carbs');
  print('${nutrition['fat']}g fat');
}
