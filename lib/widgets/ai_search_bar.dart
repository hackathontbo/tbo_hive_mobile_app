import 'package:flutter/material.dart';
// Ensure these imports match your actual folder structure
import 'ai_chat_sheet.dart';
import '../screens/translator_screen.dart'; // Import the translator screen

class AISearchBar extends StatelessWidget {
  const AISearchBar({super.key});

  void _showAIChat(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AIChatSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tapping anywhere on the bar (except specific buttons) opens AI Chat
      onTap: () => _showAIChat(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: AbsorbPointer(
          // AbsorbPointer prevents the TextField from gaining focus directly,
          // allowing the parent GestureDetector to handle the tap.
          // However, we must ensure the buttons inside suffixIcon are NOT absorbed.
          absorbing: false,
          child: TextField(
            readOnly: true, // Prevents keyboard from appearing
            onTap: () => _showAIChat(context), // Logic for tapping text field
            decoration: InputDecoration(
              hintText: "Ask AI for flights, hotels...",
              hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
              prefixIcon: const Icon(Icons.auto_awesome, color: Colors.purpleAccent),

              // --- UPDATED SUFFIX ICONS ---
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min, // Shrink to fit children
                children: [
                  // 1. Voice Translator Button
                  IconButton(
                    icon: const Icon(Icons.translate, color: Colors.grey),
                    tooltip: "Voice Translator",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MultiLanguageTranslator()),
                      );
                    },
                  ),

                  // 2. Search/Go Button
                  GestureDetector(
                    onTap: () => _showAIChat(context),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
          ),
        ),
      ),
    );
  }
}