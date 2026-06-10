import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/gemini_service.dart';

class CreatePlanScreen extends StatefulWidget {
  const CreatePlanScreen({super.key});

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends State<CreatePlanScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  // Futuristic Bright Colors
  static const Color neonPink = Color(0xFFFF007F);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonGreen = Color(0xFF00FF9C);
  static const Color neonYellow = Color(0xFFFFF700);
  static const Color darkBg = Color(0xFF020408);
  static const Color panelBg = Color(0xFF0D1117);

  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _prefsController = TextEditingController();
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _roomsController = TextEditingController();
  
  String _travelPace = 'Balanced';
  String _companion = 'Solo';
  String _mood = 'Relaxing';
  int _days = 3;

  bool _isGenerating = false;
  Map<String, dynamic>? _aiOutput;
  String? _rawAiText;
  String? _aiError;

  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    _prefsController.dispose();
    _activityController.dispose();
    _foodController.dispose();
    _roomsController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isGenerating = true;
        _aiOutput = null;
        _rawAiText = null;
        _aiError = null;
      });
      _fadeController.reset();

      final destination = _destinationController.text.trim();
      final budget = _budgetController.text.trim();
      final preferences = _prefsController.text.trim();
      final activities = _activityController.text.trim();
      final food = _foodController.text.trim();
      final rooms = _roomsController.text.trim();

      final prompt = """
Generate a detailed travel itinerary for $destination for $_days days.

User input:
- Budget: $budget
- Interests & vibes: $preferences
- Must-see / activities: $activities
- Food interests: $food
- Room preference: $rooms
- Pace: $_travelPace
- Companion: $_companion
- Mood: $_mood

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

      final gemini = GeminiService();
      String responseText;
      try {
        responseText = await gemini.generateText(prompt);
      } catch (e) {
        responseText = 'Exception: $e';
      }

      Map<String, dynamic>? plan;
      String? parseError;
      try {
        final cleaned = _extractJsonObject(responseText);
        final decoded = jsonDecode(cleaned);
        if (decoded is Map<String, dynamic>) {
          plan = decoded;
        } else {
          parseError = 'AI response is not a JSON object.';
        }
      } catch (e) {
        print('--- PARSING ERROR ---');
        print('Raw: $responseText');
        print('Error: $e');
        parseError = 'Could not parse AI response as JSON.';
      }

      if (mounted) {
        setState(() {
          _aiOutput = plan;
          _rawAiText = plan == null ? responseText : null;
          _aiError = parseError;
          _isGenerating = false;
        });
        _fadeController.forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text('TRIP ARCHITECT HUD', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.w900)),
        backgroundColor: darkBg,
        foregroundColor: neonCyan,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderStatus(),
              const SizedBox(height: 24),
              
              // PRIMARY PARAMETERS
              _buildSectionTitle('PRIMARY TARGET'),
              _buildHudInputPanel(
                controller: _destinationController,
                label: 'DESTINATION COORDINATES',
                icon: Icons.gps_fixed,
                accent: neonCyan,
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(child: _buildHudInputPanel(
                    controller: _budgetController,
                    label: 'FISCAL LIMIT',
                    icon: Icons.payments,
                    accent: neonGreen,
                  )),
                  const SizedBox(width: 16),
                  Expanded(child: _buildHudDropdownPanel(
                    label: 'DURATION',
                    child: DropdownButton<int>(
                      value: _days,
                      isExpanded: true,
                      dropdownColor: panelBg,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      items: [1, 3, 5, 7, 10, 14].map((d) => DropdownMenuItem(value: d, child: Text('$d DAYS'))).toList(),
                      onChanged: (v) => setState(() => _days = v!),
                      underline: const SizedBox(),
                    ),
                    accent: neonYellow,
                  )),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // SECONDARY PARAMETERS
              _buildSectionTitle('MISSION CONFIG'),
              Row(
                children: [
                  Expanded(child: _buildHudInputPanel(
                    controller: _foodController,
                    label: 'FOOD PROTOCOL',
                    icon: Icons.restaurant,
                    accent: neonPink,
                  )),
                  const SizedBox(width: 16),
                  Expanded(child: _buildHudInputPanel(
                    controller: _activityController,
                    label: 'MUST-SEE OBJ',
                    icon: Icons.star,
                    accent: neonCyan,
                  )),
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildHudPanel(
                title: 'SOCIAL & PACE CONFIG',
                accent: neonGreen,
                child: Column(
                  children: [
                    _buildTinyDropdown('COMPANION', ['Solo', 'Couple', 'Family', 'Friends'], _companion, (v) => setState(() => _companion = v!)),
                    _buildTinyDropdown('PACE', ['Relaxed', 'Balanced', 'Intensive'], _travelPace, (v) => setState(() => _travelPace = v!)),
                    _buildTinyDropdown('MOOD', ['Relaxing', 'Adventurous', 'Cultural', 'Party'], _mood, (v) => setState(() => _mood = v!)),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _buildHudInputPanel(
                controller: _prefsController,
                label: 'GENERAL INTERESTS & VIBES',
                icon: Icons.tune,
                accent: neonYellow,
                maxLines: 2,
              ),

              const SizedBox(height: 32),
              
              // INITIATE BUTTON
              _buildInitiateButton(),
              
              const SizedBox(height: 40),
              
              if (_aiOutput != null) 
                FadeTransition(
                  opacity: _fadeController,
                  child: _buildFuturisticOutput(),
                ),
              if (_aiOutput == null && _rawAiText != null)
                FadeTransition(
                  opacity: _fadeController,
                  child: _buildRawOutput(),
                ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStatus() {
    return Row(
      children: [
        _statusBadge('CORE: ONLINE', neonGreen),
        const SizedBox(width: 8),
        _statusBadge('AI: READY', neonCyan),
        const Spacer(),
        const Text('SECURE LINK 525', style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1)),
      ],
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withAlpha(100)),
        color: color.withAlpha(20),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(title, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
    );
  }

  Widget _buildHudInputPanel({required TextEditingController controller, required String label, required IconData icon, required Color accent, int maxLines = 1}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'monospace'),
            decoration: InputDecoration(
              icon: Icon(icon, color: Colors.white24, size: 16),
              border: InputBorder.none,
              isDense: true,
            ),
            validator: (v) => v!.isEmpty ? 'REQUIRED' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildHudDropdownPanel({required String label, required Widget child, required Color accent}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Widget _buildHudPanel({required String title, required Widget child, required Color accent}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildTinyDropdown(String label, List<String> options, String current, Function(String?) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
        DropdownButton<String>(
          value: current,
          dropdownColor: panelBg,
          style: const TextStyle(color: neonCyan, fontSize: 12, fontWeight: FontWeight.bold),
          items: options.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: onChanged,
          underline: const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildInitiateButton() {
    return GestureDetector(
      onTap: _isGenerating ? null : _submit,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          border: Border.all(color: neonPink),
          boxShadow: [BoxShadow(color: neonPink.withAlpha(50), blurRadius: 15)],
          gradient: LinearGradient(colors: [neonPink.withAlpha(30), Colors.transparent]),
        ),
        child: Center(
          child: _isGenerating 
            ? const CircularProgressIndicator(color: neonPink)
            : const Text('INITIATE TRIP SEQUENCE', style: TextStyle(color: neonPink, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildFuturisticOutput() {
    final Map<String, dynamic> output = _aiOutput ?? {};
    final insights = (output['insights'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final itinerary = (output['itinerary'] as List?)?.cast<dynamic>() ?? const [];
    final hiddenGems = (output['hiddenGems'] as List?)?.cast<dynamic>() ?? const [];
    final packingList = (output['packingList'] as List?)?.cast<dynamic>() ?? const [];
    final safetyInfo = (output['safetyInfo'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHudPanel(
          title: 'AI MATCH ANALYSIS',
          accent: neonCyan,
          child: Row(
            children: [
              Text(
                '${insights['matchScore'] ?? '0%'}',
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  '${insights['budgetAnalysis'] ?? 'Budget aligned with destination requirements.'}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildHudPanel(
          title: 'LOCAL TIP',
          accent: neonGreen,
          child: Text(
            '${insights['localTip'] ?? 'Respect local customs and carry some local currency.'}',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ),
        const SizedBox(height: 12),
        _buildHudPanel(
          title: 'ACCESSIBILITY',
          accent: neonYellow,
          child: Text(
            '${insights['accessibilityInsight'] ?? 'Standard accessibility reported for main areas.'}',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ),
        if (hiddenGems.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildHudPanel(
            title: 'HIDDEN GEMS',
            accent: neonPink,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: hiddenGems
                  .map(
                    (g) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: neonPink.withAlpha(20),
                        border: Border.all(color: neonPink.withAlpha(80)),
                      ),
                      child: Text(
                        '$g',
                        style: const TextStyle(color: neonPink, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (packingList.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildHudPanel(
            title: 'PACKING LIST',
            accent: neonCyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: packingList
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• $p', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (safetyInfo.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildHudPanel(
            title: 'SAFETY PROTOCOL',
            accent: neonGreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((safetyInfo['emergencyNumber'] ?? '').toString().isNotEmpty)
                  Text(
                    'Emergency: ${safetyInfo['emergencyNumber']}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                if ((safetyInfo['safeAreas'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Safer areas: ${safetyInfo['safeAreas']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
                if ((safetyInfo['advice'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${safetyInfo['advice']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        ...itinerary.whereType<Map>().map((day) => _buildDayPacket(day.cast<String, dynamic>())),
      ],
    );
  }

  Widget _buildDayPacket(Map<String, dynamic> day) {
    final List planItems = (day['plan'] as List?) ?? [];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: neonPink.withAlpha(30),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: neonPink, size: 14),
                const SizedBox(width: 8),
                Text('SEQUENCE DAY ${day['day'] ?? '?'}', style: const TextStyle(color: neonPink, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: planItems.map((item) {
                if (item is Map) {
                  return _buildItemHUD(item.cast<String, dynamic>());
                }
                return const SizedBox.shrink();
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemHUD(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item['time'] ?? '--:--', style: const TextStyle(color: neonCyan, fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((item['title'] ?? 'ACTIVITY').toString().toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                Text((item['description'] ?? 'No description available.').toString(), style: const TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRawOutput() {
    return _buildHudPanel(
      title: _aiError == null ? 'AI OUTPUT' : 'AI OUTPUT (UNSTRUCTURED)',
      accent: neonPink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_aiError != null) ...[
            Text(
              _aiError!,
              style: const TextStyle(color: neonPink, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            _rawAiText ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.35),
          ),
        ],
      ),
    );
  }

  String _extractJsonObject(String input) {
    final text = input.trim();
    if (text.startsWith('{') && text.endsWith('}')) return text;
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start >= 0 && end > start) return text.substring(start, end + 1);
    return text;
  }
}
