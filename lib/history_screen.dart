import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  final String catId;

  const HistoryScreen({super.key, required this.catId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Placeholder data for the history. This will be replaced with Firebase data later.
  final List<Map<String, dynamic>> _feedingHistory = [
    {
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)),
      'catWeight': 5.2,
      'foodAmount': 50,
    },
    {
      'timestamp': DateTime.now().subtract(const Duration(hours: 12)),
      'catWeight': 5.1,
      'foodAmount': 48,
    },
    {
      'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      'catWeight': 5.1,
      'foodAmount': 52,
    },
    {
      'timestamp': DateTime.now().subtract(const Duration(days: 1, hours: 4)),
      'catWeight': 5.0,
      'foodAmount': 50,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Riwayat Pemberian Pakan',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _feedingHistory.length,
        itemBuilder: (context, index) {
          final historyItem = _feedingHistory[index];
          return _buildHistoryCard(historyItem);
        },
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> historyItem) {
    final formattedDate = DateFormat('EEEE, d MMMM y', 'id_ID').format(historyItem['timestamp']);
    final formattedTime = DateFormat('HH:mm').format(historyItem['timestamp']);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$formattedDate - $formattedTime',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(Icons.monitor_weight_outlined, '${historyItem['catWeight']} kg', Colors.blue),
                _buildInfoChip(Icons.restaurant_menu, '${historyItem['foodAmount']} gr', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
