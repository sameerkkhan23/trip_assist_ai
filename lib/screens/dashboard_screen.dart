import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';
import 'package:trip_assist_ai/screens/add_traveler_screen.dart';
import 'package:trip_assist_ai/screens/chat_screen.dart';
import 'package:trip_assist_ai/screens/itinerary_timeline_screen.dart';
import 'package:trip_assist_ai/screens/new_itinerary_screen.dart';
import 'package:trip_assist_ai/screens/notifications_setup_screen.dart';
import 'package:trip_assist_ai/screens/view_stats_screen.dart';
import 'package:trip_assist_ai/widgets/agency_stats_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    await provider.fetchItineraries();
    await provider.fetchStats();
  }

  void _showDeleteConfirmation(Itinerary itinerary) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete the "${itinerary.title}" itinerary?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Provider.of<AppProvider>(context, listen: false).deleteItinerary(itinerary.id);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Provider.of<AppProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: _refreshData,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: AgencyStatsCard(
                    itineraryCount: provider.stats['itineraries'] ?? 0,
                    travelerCount: provider.stats['travelers'] ?? 0,
                    whatsAppCount: provider.stats['whatsApp'] ?? 0,
                    onRefresh: _refreshData,
                  ),
                ),
                if (provider.isLoading && provider.itineraries.isEmpty)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (provider.itineraries.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.card_travel, size: 80, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('No itineraries found.', style: TextStyle(fontSize: 18)),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      itemCount: provider.itineraries.length,
                      itemBuilder: (context, index) {
                        final itinerary = provider.itineraries[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(left: 16, right: 0, top: 8, bottom: 8),
                            leading: const Icon(Icons.flight, color: Colors.deepPurple, size: 36),
                            title: Text(itinerary.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${itinerary.destination} • ${itinerary.durationInDays} days'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ItineraryTimelineScreen(itinerary: itinerary),
                                ),
                              );
                            },
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                switch (value) {
                                  case 'ai_chat':
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(itinerary: itinerary)));
                                    break;
                                  case 'add_traveler':
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => AddTravelerScreen(itinerary: itinerary)));
                                    break;
                                  case 'notifications':
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationsSetupScreen(itinerary: itinerary)));
                                    break;
                                  case 'view_stats':
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewStatsScreen(itineraryId: itinerary.id)));
                                    break;
                                  case 'delete':
                                    _showDeleteConfirmation(itinerary);
                                    break;
                                }
                              },
                              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                const PopupMenuItem<String>(
                                  value: 'ai_chat',
                                  child: ListTile(leading: Icon(Icons.chat_bubble_outline), title: Text('AI Chat')),
                                ),
                                const PopupMenuItem<String>(
                                  value: 'add_traveler',
                                  child: ListTile(leading: Icon(Icons.person_add_alt_1_outlined), title: Text('Add Travelers')),
                                ),
                                const PopupMenuItem<String>(
                                  value: 'notifications',
                                  child: ListTile(leading: Icon(Icons.notifications_outlined), title: Text('Notifications')),
                                ),
                                const PopupMenuItem<String>(
                                  value: 'view_stats',
                                  child: ListTile(leading: Icon(Icons.show_chart), title: Text('View Stats')),
                                ),
                                const PopupMenuDivider(),
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.red), title: Text('Delete', style: TextStyle(color: Colors.red))),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewItineraryScreen()),
          );
        },
        tooltip: 'New Itinerary',
        child: const Icon(Icons.add),
      ),
    );
  }
}
