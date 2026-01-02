import 'package:flutter/material.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/screens/add_traveler_screen.dart';
import 'package:trip_assist_ai/screens/notifications_setup_screen.dart';

class ItineraryTimelineScreen extends StatelessWidget {
  final Itinerary itinerary;

  const ItineraryTimelineScreen({super.key, required this.itinerary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(itinerary.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NotificationsSetupScreen(itinerary: itinerary),
                ),
              );
            },
            tooltip: 'Setup Notifications',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: itinerary.days.length,
        itemBuilder: (context, index) {
          final day = itinerary.days[index];
          // Handle case where a day might have no activities
          if (day.activities.isEmpty) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: ExpansionTile(
                title: Text(
                  'Day ${day.dayNumber}: ${day.title}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No activities scheduled for this day.'),
                  ),
                ],
              ),
            );
          }

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(
                'Day ${day.dayNumber}: ${day.title}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              initiallyExpanded: index == 0,
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: day.activities.map((activity) {
                final isLastActivity = day.activities.last == activity;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Timeline visual part
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 4),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!isLastActivity)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: Theme.of(context).primaryColor.withOpacity(0.5),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      // Timeline content part
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activity.time,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                activity.description,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTravelerScreen(itinerary: itinerary),
            ),
          );
        },
        tooltip: 'Add Traveler',
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
