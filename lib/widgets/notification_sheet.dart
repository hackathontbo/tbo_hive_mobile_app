import 'package:flutter/material.dart';

class NotificationSheet extends StatelessWidget {
  const NotificationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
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
              // 1. Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // 2. Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Notifications",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text("Mark all read"),
                    )
                  ],
                ),
              ),
              const Divider(height: 1),

              // 3. Notification List
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: 10,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    // Mocking different notification types based on index
                    if (index == 0) return _buildSectionHeader("New");
                    if (index == 3) return _buildSectionHeader("Earlier");
                    if (index == 1 || index == 2) {
                      return _buildNotificationItem(index, isNew: true);
                    }
                    return _buildNotificationItem(index, isNew: false);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  Widget _buildNotificationItem(int index, {required bool isNew}) {
    // Simulating Data
    final isFollow = index % 4 == 0;
    final isSystem = index == 2; // e.g., Flight update

    return Container(
      color: isNew ? Colors.blue.withOpacity(0.05) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar / Icon
          Stack(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isSystem ? Colors.orange[100] : Colors.grey[200],
                backgroundImage: isSystem ? null : NetworkImage('https://i.pravatar.cc/150?img=${index + 5}'),
                child: isSystem ? const Icon(Icons.airplane_ticket, color: Colors.orange) : null,
              ),
              if (isNew)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const CircleAvatar(radius: 6, backgroundColor: Colors.blue),
                  ),
                )
            ],
          ),
          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black, fontSize: 14),
                    children: [
                      if (isSystem) ...[
                        const TextSpan(text: "Trip Update: ", style: TextStyle(fontWeight: FontWeight.bold)),
                        const TextSpan(text: "Your flight to Tokyo has been delayed by 30 mins."),
                      ] else ...[
                        TextSpan(text: "User_$index ", style: const TextStyle(fontWeight: FontWeight.bold)),
                        TextSpan(text: isFollow ? "started following you." : "liked your photo from Bali. ❤️"),
                      ]
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isNew ? "2m ago" : "Yesterday",
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),

          // Action Button or Thumbnail
          if (isFollow)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(60, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  elevation: 0,
                ),
                child: const Text("Follow", style: TextStyle(fontSize: 12)),
              ),
            )
          else if (!isSystem)
            Container(
              margin: const EdgeInsets.only(left: 8),
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage("https://picsum.photos/100?random=$index"),
                  fit: BoxFit.cover,
                ),
              ),
            )
        ],
      ),
    );
  }
}