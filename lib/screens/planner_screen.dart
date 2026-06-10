import 'package:flutter/material.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  static const Color darkBackground = Color(0xFF121212);
  static const Color neonCyan = Color(0xFF00E5FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackground,
      appBar: AppBar(
        title: const Text('MY SAVED SEQUENCES', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: darkBackground,
        iconTheme: const IconThemeData(color: neonCyan),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSavedTripCard('PARIS EXPEDITION', 'Completed · 10 Days', Icons.check_circle, neonCyan),
          const SizedBox(height: 16),
          _buildSavedTripCard('TOKYO OPERATION', 'Draft · 5 Days', Icons.pending, Colors.amber),
        ],
      ),
    );
  }

  Widget _buildSavedTripCard(String title, String status, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 4),
                Text(status, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
        ],
      ),
    );
  }
}
