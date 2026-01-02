import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/models/notification.dart' as model;
import 'package:trip_assist_ai/models/traveler.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationsSetupScreen extends StatefulWidget {
  final Itinerary itinerary;
  const NotificationsSetupScreen({super.key, required this.itinerary});

  @override
  State<NotificationsSetupScreen> createState() => _NotificationsSetupScreenState();
}

class _NotificationsSetupScreenState extends State<NotificationsSetupScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).fetchNotifications(widget.itinerary.id);
      Provider.of<AppProvider>(context, listen: false).fetchTravelersForItinerary(widget.itinerary.id);
    });
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'cab':
        return Icons.local_taxi;
      default:
        return Icons.notifications;
    }
  }

  void _showSendMessageDialog() {
    final travelers = Provider.of<AppProvider>(context, listen: false).travelers;
    if (travelers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No travelers found for this itinerary.')),
      );
      return;
    }

    Traveler? selectedTraveler = travelers.first;
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Send a Message'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DropdownButton<Traveler>(
                    value: selectedTraveler,
                    onChanged: (Traveler? newValue) {
                      setState(() {
                        selectedTraveler = newValue!;
                      });
                    },
                    items: travelers.map<DropdownMenuItem<Traveler>>((Traveler traveler) {
                      return DropdownMenuItem<Traveler>(
                        value: traveler,
                        child: Text(traveler.name),
                      );
                    }).toList(),
                  ),
                  TextField(
                    controller: messageController,
                    decoration: const InputDecoration(hintText: "Type your message here..."),
                    maxLines: 3,
                  ),
                ],
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Send'),
              onPressed: () {
                if (selectedTraveler != null && messageController.text.isNotEmpty) {
                  _launchWhatsApp(selectedTraveler!.phone, messageController.text);
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a traveler and enter a message.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchWhatsApp(String phone, String message) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final whatsappUrl = Uri.parse("https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}");

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch WhatsApp. Is it installed?')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5), // Light purple background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120.0),
        child: AppBar(
          backgroundColor: Colors.deepPurple.shade300,
          elevation: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notifications', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(widget.itinerary.title, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
          ),
        ),
      ),      
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final notifications = provider.notifications.where((n) => n.itineraryId == widget.itinerary.id).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('${provider.travelers.length} travelers • ${notifications.length} notifications', style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.deepPurple.shade50,
                                  child: Icon(_getIconForType(notification.type), color: Colors.deepPurple, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(notification.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.send, color: Colors.green.shade800, size: 20),
                                )
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(notification.message, style: const TextStyle(color: Colors.black87, fontSize: 14)),
                            const SizedBox(height: 12),
                            Text(notification.travelerName, style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w500)),
                            const Divider(height: 24),
                            Row(
                              children: [
                                const Icon(Icons.watch_later_outlined, size: 16, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text(DateFormat.yMMMd().add_jm().format(notification.scheduledAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(notification.status.toUpperCase(), style: TextStyle(color: Colors.orange.shade800, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSendMessageDialog,
        label: const Text('Send Message'),
        icon: const Icon(Icons.message),
      ),
    );
  }
}
