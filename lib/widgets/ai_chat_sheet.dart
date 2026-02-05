import 'package:flutter/material.dart';
import 'agent_chat_screen.dart';

class AIChatSheet extends StatefulWidget {
  const AIChatSheet({super.key});

  @override
  State<AIChatSheet> createState() => _AIChatSheetState();
}

class _AIChatSheetState extends State<AIChatSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _awaitingItineraryDetails = false;

  final List<Map<String, dynamic>> _messages = [
    {
      'message': "Hello! I'm your TBO AI assistant. How can I help you today?",
      'isAI': true,
      'type': 'text',
    },
  ];

  void _handleSubmitted(String text) {
    if (text.trim().isEmpty) return;

    _textController.clear();

    setState(() {
      _messages.add({
        'message': text,
        'isAI': false,
        'type': 'text',
      });
    });

    _scrollToBottom();

    // Simulate AI Thinking
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      String lowerText = text.toLowerCase();
      String responseText = "";
      String responseType = "text";
      List<dynamic>? cardData;
      bool shouldRedirect = false;

      // Logic
      if (_awaitingItineraryDetails) {
        _awaitingItineraryDetails = false;
        responseText = "Great! Based on your preferences, here is a suggested itinerary:";
        responseType = "card";
        cardData = [
          {
            "title": "Breakfast at Café Kyoto",
            "subtitle": "Traditional Japanese Breakfast • \$\$",
            "icon": Icons.coffee,
            "time": "08:00 AM"
          },
          {
            "title": "Visit Fushimi Inari Shrine",
            "subtitle": "Historical Site • Free Entry",
            "icon": Icons.temple_buddhist,
            "time": "10:00 AM"
          },
        ];
      } else if (lowerText.contains("book") || lowerText.contains("hotel") || lowerText.contains("flight")) {
        responseText = "Certainly! I am connecting you to a live agent to assist with your booking immediately...";
        shouldRedirect = true;
      } else if (lowerText.contains("hi") || lowerText.contains("hello")) {
        responseText = "Hello there! How can I assist you with your travel plans today?";
      } else if (lowerText.contains("iteranaries") || lowerText.contains("itinerary") || lowerText.contains("trip")) {
        responseText = "I'd love to help plan your trip! Could you please tell me:\n\n1. Destination\n2. Number of days\n3. Purpose (Leisure/Business)\n4. Budget";
        _awaitingItineraryDetails = true;
      } else {
        responseText = "I didn't quite catch that. You can ask for itineraries or say 'I want to book a hotel'.";
      }

      setState(() {
        _messages.add({
          'message': responseText,
          'isAI': true,
          'type': responseType,
          'data': cardData
        });
      });
      _scrollToBottom();

      if (shouldRedirect) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AgentChatScreen(
                  agentName: "Support Agent",
                  agentImage: "https://i.pravatar.cc/150?img=60",
                ),
              ),
            );
          }
        });
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.95,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      // IMPORTANT: Use the scrollController provided by the sheet if you want drag-to-dismiss behavior,
      // but since you use your own controller for auto-scrolling, we keep yours.
      builder: (_, sheetScrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.purpleAccent),
                        SizedBox(width: 8),
                        Text(
                          "AI Travel Assistant",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Chat List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];

                    if (msg['type'] == 'card') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ChatBubble(message: msg['message'], isAI: true),
                          const SizedBox(height: 8),
                          if (msg['data'] != null)
                            ...((msg['data'] as List).map((item) => _ItineraryCard(data: item))),
                        ],
                      );
                    } else {
                      return _ChatBubble(
                        message: msg['message'],
                        isAI: msg['isAI'],
                      );
                    }
                  },
                ),
              ),

              // Input Area
              _buildChatInput(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatInput() {
    // 1. Calculate the keyboard height (viewInsets.bottom)
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      // 2. Add the keyboard height to your default bottom padding
      padding: EdgeInsets.fromLTRB(16, 10, 16, 30 + bottomPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _textController,
                onSubmitted: _handleSubmitted,
                // Ensures the text field scrolls into view
                scrollPadding: EdgeInsets.only(bottom: bottomPadding + 40),
                decoration: const InputDecoration(
                  hintText: "Type your request...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _handleSubmitted(_textController.text),
            child: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.send, color: Colors.white, size: 20),
            ),
          )
        ],
      ),
    );
  }
}

// ... _ChatBubble and _ItineraryCard classes remain the same ...
class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isAI;
  const _ChatBubble({required this.message, required this.isAI});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isAI ? Colors.grey[200] : Colors.blueAccent,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isAI ? 0 : 15),
            bottomRight: Radius.circular(isAI ? 15 : 0),
          ),
        ),
        child: Text(
          message,
          style: TextStyle(color: isAI ? Colors.black87 : Colors.white),
        ),
      ),
    );
  }
}

class _ItineraryCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ItineraryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10, left: 4),
      padding: const EdgeInsets.all(12),
      width: MediaQuery.of(context).size.width * 0.8,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(data['icon'], color: Colors.blueAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  data['subtitle'],
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}