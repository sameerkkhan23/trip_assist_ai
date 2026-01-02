import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';
import 'package:dash_chat_2/dash_chat_2.dart';

class ChatScreen extends StatefulWidget {
  final Itinerary itinerary;
  const ChatScreen({super.key, required this.itinerary});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatUser _user = ChatUser(id: '1', firstName: 'You');
  final ChatUser _assistant = ChatUser(id: '2', firstName: 'AI Assistant');
  List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    // Add initial welcome messages
    _messages = [
      ChatMessage(
        user: _assistant,
        createdAt: DateTime.now(),
        text: 'Welcome to your ${widget.itinerary.title} Travel Assistant!',
      ),
      ChatMessage(
        user: _assistant,
        createdAt: DateTime.now(),
        text: 'I know your complete trip details:\n'
            '**Destination:** ${widget.itinerary.destination}\n'
            '**Dates:** ${widget.itinerary.startDate.day}/${widget.itinerary.startDate.month} - ${widget.itinerary.endDate.day}/${widget.itinerary.endDate.month}, ${widget.itinerary.endDate.year}\n'
            'Ask me about flights, hotels, weather, food, or emergencies!',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF8A2387), Color(0xFFE94057), Color(0xFFF27121)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: DashChat(
                currentUser: _user,
                onSend: (ChatMessage message) async {
                  setState(() {
                    _messages.insert(0, message);
                  });
                  try {
                    final response = await provider.getChatbotResponse(message.text);
                    final assistantMessage = ChatMessage(
                      user: _assistant,
                      createdAt: DateTime.now(),
                      text: response,
                    );
                    setState(() {
                      _messages.insert(0, assistantMessage);
                    });
                  } catch (e) {
                    final errorMessage = ChatMessage(
                      user: _assistant,
                      createdAt: DateTime.now(),
                      text: "Sorry, I couldn't get a response. Please try again.",
                    );
                    setState(() {
                      _messages.insert(0, errorMessage);
                    });
                  }
                },
                messages: _messages,
                messageOptions: const MessageOptions(
                  currentUserContainerColor: Colors.white,
                  currentUserTextColor: Colors.black,
                  containerColor: Colors.white70,
                  textColor: Colors.black,
                ),
                inputOptions: InputOptions(
                  inputDecoration: InputDecoration(
                    hintText: 'Ask about your trip... (flight, hotel, weather)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Colors.deepPurple.withAlpha((255 * 0.8).round()),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.travel_explore, color: Colors.white, size: 40),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.itinerary.title,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      'AI Travel Assistant',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
