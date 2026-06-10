import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  final String _apiKey = dotenv.get('GEMINI_API_KEY', fallback: '');

  static const String _model = 'gemini-1.5-flash';
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  Future<String> generateText(String prompt) async {
    try {
      final Uri url = Uri.parse('$_baseUrl?key=$_apiKey');

      final Map<String, dynamic> requestBody = {
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final String text = responseData['candidates'][0]['content']['parts'][0]['text'];
        
        // Clean up markdown code blocks if the AI includes them
        return text
            .replaceAll('```json', '')
            .replaceAll('```JSON', '')
            .replaceAll('```', '')
            .trim();
      } else {
        print('--- GEMINI API ERROR ---');
        print('Status Code: ${response.statusCode}');
        print('Response Body: ${response.body}');
        print('------------------------');
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      print('--- GEMINI SERVICE EXCEPTION ---');
      print('Exception: $e');
      print('-------------------------------');
      return 'Exception: $e';
    }
  }
}
