import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_models.dart';

class ApiService {
  // Change this to your FastAPI server URL
  static const String baseUrl = 'http://localhost:8000'; // Android emulator default

  static Future<WordGridResponse> generateWordGrid({
    required String theme,
    required int wordCount,
    required String difficulty,
  }) async {
    final uri = Uri.parse('$baseUrl/generate');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'theme': theme,
        'word_count': wordCount,
        'difficulty': difficulty,
      }),
    );

    if (response.statusCode == 200) {
      return WordGridResponse.fromJson(jsonDecode(response.body));
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Unknown error from server');
    }
  }
}
