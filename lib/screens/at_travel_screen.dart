import 'package:flutter/material.dart';
import '../services/gemini_service.dart';

class AiTravelScreen extends StatefulWidget {
  const AiTravelScreen({super.key});

  @override
  _AiTravelScreenState createState() => _AiTravelScreenState();
}

class _AiTravelScreenState extends State<AiTravelScreen> {
  final GeminiService _geminiService = GeminiService();
  String _aiResponse = "Ask me to plan a trip!";
  bool _isLoading = false;

  void _fetchTravelPlan() async {
    setState(() {
      _isLoading = true;
    });

    // Call the HTTP function we created
    final result = await _geminiService.generateText(
        "Give me a 1-day travel itinerary for Paris."
    );

    if (mounted) {
      setState(() {
        _aiResponse = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Planner (HTTP)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchTravelPlan,
              child: Text(_isLoading ? 'Thinking...' : 'Generate Plan'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(_aiResponse),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
