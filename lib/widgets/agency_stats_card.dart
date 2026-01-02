import 'package:flutter/material.dart';

class AgencyStatsCard extends StatelessWidget {
  final int itineraryCount;
  final int travelerCount;
  final int whatsAppCount;
  final VoidCallback onRefresh;

  const AgencyStatsCard({
    super.key,
    required this.itineraryCount,
    required this.travelerCount,
    required this.whatsAppCount,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: const Color(0xFFE0F2F1), // Light teal background
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildStatsRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(Icons.bar_chart, color: Color(0xFF00796B)),
            SizedBox(width: 8),
            Text(
              'Agency Stats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00796B),
              ),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh, size: 18, color: Color(0xFF00796B)),
          label: const Text('Refresh', style: TextStyle(color: Color(0xFF00796B))),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(Icons.library_books_outlined, itineraryCount.toString(), 'Itineraries'),
        _buildStatItem(Icons.groups_outlined, travelerCount.toString(), 'Travelers'),
        _buildStatItem(Icons.phone_android_outlined, whatsAppCount.toString(), 'WhatsApp'),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00796B), size: 30),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D40),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}
