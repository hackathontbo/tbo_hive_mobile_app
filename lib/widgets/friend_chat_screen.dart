import 'package:flutter/material.dart';

class FriendChatScreen extends StatelessWidget {
  final String friendName;
  final String friendImage;

  const FriendChatScreen({
    super.key,
    required this.friendName,
    required this.friendImage,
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
            CircleAvatar(
              backgroundImage: NetworkImage(friendImage),
              radius: 18,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(friendName, style: const TextStyle(color: Colors.black, fontSize: 16)),
                const Text("Online", style: TextStyle(color: Colors.green, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.videocam_outlined, color: Colors.black)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined, color: Colors.black)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                // Dummy Chat Bubbles
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(label: Text("Hey! Are we still on for the trip?")),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Chip(
                    backgroundColor: Colors.blue,
                    label: Text("Yes! Can't wait.", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          _buildInputArea(isAgent: false),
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