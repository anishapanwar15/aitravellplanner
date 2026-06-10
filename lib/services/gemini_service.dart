import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  final String _apiKey = dotenv.get('GEMINI_API_KEY', fallback: '');

  // Using the endpoint and model from your curl command
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent';

  Future<String> generateText(String prompt) async {
    try {
      if (_apiKey.isEmpty) {
        print('--- GEMINI ERROR: API KEY IS EMPTY ---');
        return 'Error: API Key is missing. Check your .env file.';
      }

      final Uri url = Uri.parse(_baseUrl);
      print('--- CALLING GEMINI API (v1beta) ---');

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
        headers: {
          'Content-Type': 'application/json',
          'X-goog-api-key': _apiKey,
        },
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
