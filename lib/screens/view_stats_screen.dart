import 'package:flutter/material.dart';

class ViewStatsScreen extends StatelessWidget {
  final String itineraryId;
  const ViewStatsScreen({super.key, required this.itineraryId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Itinerary Stats'),
      ),
      body: const Center(
        child: Text('Statistics for this itinerary will be shown here.'),
      ),
    );
  }
}
