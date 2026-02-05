import 'package:flutter/material.dart';

class AgentChatScreen extends StatelessWidget {
  final String agentName;
  final String agentImage;

  const AgentChatScreen({
    super.key,
    required this.agentName,
    required this.agentImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const BackButton(color: Colors.black),
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(backgroundImage: NetworkImage(agentImage), radius: 18),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: Icon(Icons.verified, color: Colors.blue, size: 14),
                )
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(agentName, style: const TextStyle(color: Colors.black, fontSize: 16)),
                const Text("Support Agent", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.black)),
        ],
      ),
      body: Column(
        children: [
          // Support Ticket Info Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: Colors.amber[50],
            child: const Text(
              "Ticket #9283 - Refund Request",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.brown, fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Text("Hello, how can I help you with your booking today?"),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildInputArea(isAgent: true),
        ],
      ),
    );
  }
}

// Helper Widget for Input Bar
Widget _buildInputArea({required bool isAgent}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Colors.grey[200]!)),
    ),
    child: Row(
      children: [
        Icon(Icons.add_circle_outline, color: isAgent ? Colors.grey : Colors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 45,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text("Type a message...", style: TextStyle(color: Colors.grey)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(Icons.send, color: isAgent ? Colors.blue[800] : Colors.blue),
      ],
    ),
  );
}