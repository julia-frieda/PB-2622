import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dotenv/dotenv.dart';

Future<String> getAccessToken(DotEnv dotEnv) async {
  final clientId = dotEnv['FATSECRET_API_CLIENT_ID']!;
  final clientSecret = dotEnv['FATSECRET_API_CLIENT_SECRET']!;
  final authHeader = 'Basic ${base64Encode(utf8.encode('$clientId:$clientSecret'))}';
  final response = await http.post(
    Uri.parse('https://oauth.fatsecret.com/connect/token'),
    headers: {
      'Authorization': authHeader,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: 'grant_type=client_credentials&scope=nlp image-recognition localization',
  );
  if (response.statusCode != 200) {
    throw Exception('${response.statusCode} ${response.body}');
  }
  final data = json.decode(response.body);
  return data['access_token'];
}

Future<Map<String, dynamic>> analyzeMealText(String nlpUrl, String token, String nlpDescription) async {
  final response = await http.post(
    Uri.parse(nlpUrl),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({'user_input': nlpDescription, 'region': 'DE'}),
  );
  if (response.statusCode != 200) {
    throw Exception('NPL Error: ${response.statusCode} ${response.body}');
  }
  final responseBody = json.decode(response.body);
  return responseBody;
}

Future<Map<String, dynamic>> analyzeMealImage(String imageUrl, String token, File imageFile) async {
  final bytes = await imageFile.readAsBytes();
  final imageB64 = base64Encode(bytes);
  final response = await http.post(
    Uri.parse(imageUrl),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({'image_b64': imageB64, 'region': 'DE'}),
  );
  if (response.statusCode != 200) {
    throw Exception('Image error: ${response.statusCode} ${response.body}');
  }
  final responseBody = json.decode(response.body);
  return responseBody;
}

Map<String, dynamic>? extractNutrition(Map<String, dynamic> response) {
  double parseDouble(dynamic value) => double.tryParse(value?.toString() ?? '0') ?? 0.0;
  final foodResponse = response['food_response'];
  double totalCalories = 0.0, totalCarbs = 0.0, totalProtein = 0.0, totalFat = 0.0, totalSugar = 0.0, totalWeight = 0.0;
  List<String> foodNames = [];
  bool foundNutrition = false;
  if (foodResponse is List && foodResponse.isNotEmpty) {
    for (final food in foodResponse) {
      final nutrition = food['eaten']?['total_nutritional_content'];
      if (nutrition != null) {
        foundNutrition = true;
        totalCalories += parseDouble(nutrition['calories']);
        totalCarbs += parseDouble(nutrition['carbohydrate']);
        totalProtein += parseDouble(nutrition['protein']);
        totalFat += parseDouble(nutrition['fat']);
        totalSugar += parseDouble(nutrition['sugar']);
        totalWeight += parseDouble(food['eaten']?['total_metric_amount']);
        if (food['food_entry_name'] != null) foodNames.add(food['food_entry_name']);
      }
    }
  }
  if (!foundNutrition) {
    return null;
  }
  return {
    'food_name': foodNames.join(', '),
    'calories': totalCalories,
    'carbohydrate': totalCarbs,
    'protein': totalProtein,
    'fat': totalFat,
    'sugar': totalSugar,
    'weight': totalWeight,
  };
}