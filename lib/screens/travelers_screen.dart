import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';

class TravelersScreen extends StatelessWidget {
  const TravelersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Travelers'),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.travelers.isEmpty) {
            return const Center(child: Text('No travelers added yet.'));
          }

          return ListView.builder(
            itemCount: provider.travelers.length,
            itemBuilder: (context, index) {
              final traveler = provider.travelers[index];
              return ListTile(
                title: Text(traveler.name),
                subtitle: Text(traveler.phone),
              );
            },
          );
        },
      ),
    );
  }
}
