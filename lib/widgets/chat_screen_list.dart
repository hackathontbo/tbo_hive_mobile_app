import 'package:flutter/material.dart';

import 'agent_chat_screen.dart';
import 'friend_chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final List<Map<String, String>> _allChats = [
    {
      "name": "Alex Murphy",
      "lastMsg": "That Kyoto trip was amazing!",
      "time": "2m ago",
      "img": "https://i.pravatar.cc/150?img=1",
      "type": "FRIEND"
    },
    {
      "name": "TBO Support Agent",
      "lastMsg": "Your refund has been processed.",
      "time": "5m ago",
      "img": "https://i.pravatar.cc/150?img=60",
      "type": "AGENT"
    },
    {
      "name": "Sarah Chen",
      "lastMsg": "Sent you the flight details.",
      "time": "1h ago",
      "img": "https://i.pravatar.cc/150?img=5",
      "type": "FRIEND"
    },
    {
      "name": "Marriott Concierge",
      "lastMsg": "Your room upgrade is confirmed.",
      "time": "Yesterday",
      "img": "https://i.pravatar.cc/150?img=12",
      "type": "AGENT"
    },
    {
      "name": "Global Travelers Group",
      "lastMsg": "John: Does anyone know a good cafe?",
      "time": "3h ago",
      "img": "https://i.pravatar.cc/150?img=8",
      "type": "FRIEND"
    },
    {
      "name": "Visa Assistance",
      "lastMsg": "Please upload your passport copy.",
      "time": "2 days ago",
      "img": "https://i.pravatar.cc/150?img=33",
      "type": "AGENT"
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _getFilteredChats(String type) {
    return _allChats.where((chat) {
      final matchesType = chat['type'] == type;
      final matchesSearch = _searchQuery.isEmpty ||
          chat['name']!.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesType && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Messages", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, color: Colors.black),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [
            Tab(text: "Friends"),
            Tab(text: "Agents"),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey),
                  hintText: "Search conversations...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChatList("FRIEND"),
                _buildChatList("AGENT"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(String type) {
    final chats = _getFilteredChats(type);

    if (chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == "FRIEND" ? Icons.people_outline : Icons.support_agent,
              size: 60,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 10),
            Text(
              "No ${type == "FRIEND" ? "friends" : "agents"} found",
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: chats.length,
      padding: const EdgeInsets.only(top: 8),
      separatorBuilder: (context, index) => const Divider(height: 1, indent: 80),
      itemBuilder: (context, index) {
        final chat = chats[index];
        final isAgent = chat['type'] == "AGENT";

        return ListTile(
          onTap: () {
            // --- UPDATED NAVIGATION LOGIC ---
            if (isAgent) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AgentChatScreen(
                    agentName: chat['name']!,
                    agentImage: chat['img']!,
                  ),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FriendChatScreen(
                    friendName: chat['name']!,
                    friendImage: chat['img']!,
                  ),
                ),
              );
            }
          },
          leading: Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(chat['img']!),
                backgroundColor: isAgent ? Colors.blue[50] : Colors.grey[200],
                child: isAgent && chat['img']!.isEmpty
                    ? const Icon(Icons.support_agent, color: Colors.blue)
                    : null,
              ),
              if (isAgent)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.verified, color: Colors.blue, size: 16),
                  ),
                )
            ],
          ),
          title: Text(chat['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(chat['lastMsg']!, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(chat['time']!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (index == 0) // Mock Unread Badge
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: const Text("1", style: TextStyle(color: Colors.white, fontSize: 10)),
                )
            ],
          ),
        );
      },
    );
  }
}