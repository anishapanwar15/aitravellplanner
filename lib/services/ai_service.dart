import 'dart:convert';
import 'gemini_service.dart';

class AiService {
  final GeminiService _gemini = GeminiService();

  Future<String> getAiResponse(String message) async {
    try {
      final prompt = "You are a helpful travel assistant. Answer this user request: $message";
      final response = await _gemini.generateText(prompt);
      // If it's a simple text response, return it. 
      // Note: generateText might return JSON if used with the other method, 
      // but here we just want a conversational response.
      return response;
    } catch (e) {
      return "I'm sorry, I'm having trouble connecting right now. How else can I help you plan your trip?";
    }
  }

  Future<Map<String, dynamic>> generateAdvancedTripPlan({
    required String place,
    required String preferences,
    required String budget,
    required String activities,
    required String food,
    required String rooms,
    required String pace,
    required String companion,
    required String mood,
    String dietary = 'None',
    String language = 'English',
    String accessibility = 'Standard',
    int days = 3,
  }) async {
    final prompt = """
    Generate a detailed travel itinerary for $place for $days days.
    User Preferences: $preferences
    Budget: $budget
    Pace: $pace
    Mood: $mood
    Companion: $companion
    Food interests: $food, Dietary: $dietary
    Room type: $rooms
    Language: $language
    Accessibility: $accessibility
    
        Return the result EXACTLY as a single JSON object. 
    DO NOT include any markdown formatting like ```json. 
    DO NOT include any conversational text before or after the JSON.
    
    Structure:
    {
      "insights": {
        "matchScore": "percentage",
        "budgetAnalysis": "string",
        "localTip": "string",
        "accessibilityInsight": "string"
      },
      "hiddenGems": ["gem1", "gem2", "gem3"],
      "packingList": ["item1", "item2", "item3"],
      "safetyInfo": {
        "emergencyNumber": "string",
        "safeAreas": "string",
        "advice": "string"
      },
      "itinerary": [
        {
          "day": 1,
          "plan": [
            {"time": "09:00 AM", "title": "string", "description": "string"},
            {"time": "01:00 PM", "title": "string", "description": "string"},
            {"time": "04:00 PM", "title": "string", "description": "string"}
          ]
        }
      ]
    }
    """;

    try {
      final response = await _gemini.generateText(prompt);
      final cleanedResponse = _extractJson(response);
      return jsonDecode(cleanedResponse);
    } catch (e) {
      print('--- AI SERVICE ERROR ---');
      print('Error parsing or fetching plan: $e');
      print('-----------------------');
      // Fallback to mock if API fails or key is missing
      return _generateMockPlan(place, preferences, budget, pace, mood, companion, food, dietary, accessibility, days);
    }
  }

  String _extractJson(String input) {
    try {
      final start = input.indexOf('{');
      final end = input.lastIndexOf('}');
      if (start >= 0 && end > start) {
        return input.substring(start, end + 1);
      }
    } catch (_) {}
    return input;
  }

  Map<String, dynamic> _generateMockPlan(String place, String preferences, String budget, String pace, String mood, String companion, String food, String dietary, String accessibility, int days) {
    List<Map<String, dynamic>> multiDayItinerary = [];
    for (int i = 1; i <= days; i++) {
      multiDayItinerary.add({
        'day': i,
        'plan': [
          {'time': '09:00 AM', 'title': 'Morning in $place', 'description': 'Explore matching $preferences.'},
          {'time': '01:00 PM', 'title': 'Local $food', 'description': 'Lunch matching $dietary.'},
          {'time': '04:00 PM', 'title': 'Afternoon $mood', 'description': 'Activity at $pace pace.'},
        ]
      });
    }
    return {
      'insights': {
        'matchScore': "92%",
        'budgetAnalysis': "Your budget is suitable for this $pace trip.",
        'localTip': "Use local apps for better navigation in $place.",
        'accessibilityInsight': "Standard access verified.",
      },
      'hiddenGems': ["Local alley market", "Quiet garden", "Old bookshop"],
      'packingList': ["Power adapter", "Comfortable shoes", "Light jacket"],
      'safetyInfo': {
        'emergencyNumber': "112",
        'safeAreas': "City Center",
        'advice': "Stay hydrated."
      },
      'itinerary': multiDayItinerary,
    };
  }
}
