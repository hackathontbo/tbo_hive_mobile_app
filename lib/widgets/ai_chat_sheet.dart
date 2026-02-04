import 'package:flutter/material.dart';

class AIChatSheet extends StatelessWidget {
  const AIChatSheet({super.key});

  @override
  Widget build(BuildContext context) {
    // Making it take up ~95% of the screen height
    return DraggableScrollableSheet(
      initialChildSize: 0.95,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // 1. Header with Title and Cross Button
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
                      onPressed: () => Navigator.pop(context), // Closes the sheet
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 2. Chat Body (Scrollable Area)
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: const [
                    _ChatBubble(
                      message: "Hello! I'm your TBO AI assistant. Where would you like to fly to today?",
                      isAI: true,
                    ),
                    _ChatBubble(
                      message: "I'm looking for a flight to Kyoto next week.",
                      isAI: false,
                    ),
                  ],
                ),
              ),

              // 3. Bottom Input Bar
              _buildChatInput(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30), // Padding for bottom notch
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
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Type your request...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.send, color: Colors.white, size: 20),
          )
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isAI;
  const _ChatBubble({required this.message, required this.isAI});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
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