import 'package:flutter/material.dart';

class SearchPeopleSheet extends StatefulWidget {
  const SearchPeopleSheet({super.key});

  @override
  State<SearchPeopleSheet> createState() => _SearchPeopleSheetState();
}

class _SearchPeopleSheetState extends State<SearchPeopleSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = "";

  // Mock Data
  final List<Map<String, dynamic>> _allUsers = [
    {"name": "Sarah Chen", "handle": "@sarah_travels", "img": "https://i.pravatar.cc/150?img=1", "isFollowing": false},
    {"name": "Mike Ross", "handle": "@mike_r", "img": "https://i.pravatar.cc/150?img=2", "isFollowing": true},
    {"name": "Jessica Pearson", "handle": "@jess_p", "img": "https://i.pravatar.cc/150?img=3", "isFollowing": false},
    {"name": "Travel Bug", "handle": "@travel_bug_official", "img": "https://i.pravatar.cc/150?img=4", "isFollowing": false},
    {"name": "David Kim", "handle": "@kim_david", "img": "https://i.pravatar.cc/150?img=5", "isFollowing": true},
    {"name": "Emma Watson", "handle": "@emma_w", "img": "https://i.pravatar.cc/150?img=6", "isFollowing": false},
  ];

  List<Map<String, dynamic>> get _filteredUsers {
    if (_query.isEmpty) return _allUsers;
    return _allUsers.where((user) =>
    user['name'].toLowerCase().contains(_query.toLowerCase()) ||
        user['handle'].toLowerCase().contains(_query.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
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

              // 2. Search Box
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _query = val),
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: "Search people...",
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = "");
                        },
                      )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
              ),

              const Divider(height: 1),

              // 3. User List
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.only(top: 10),
                  itemCount: _filteredUsers.length,
                  separatorBuilder: (context, index) => const Divider(height: 1, indent: 70),
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return ListTile(
                      onTap: () {
                        // Navigate to their profile (Mocked)
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Opening ${user['name']}'s profile..."))
                        );
                      },
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(user['img']),
                      ),
                      title: Text(
                          user['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Text(
                          user['handle'],
                          style: TextStyle(color: Colors.grey[600])
                      ),
                      trailing: _buildFollowButton(user),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFollowButton(Map<String, dynamic> user) {
    bool isFollowing = user['isFollowing'];
    return ElevatedButton(
      onPressed: () {
        setState(() {
          user['isFollowing'] = !isFollowing;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isFollowing ? Colors.grey[200] : Colors.blue,
        foregroundColor: isFollowing ? Colors.black : Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(isFollowing ? "Following" : "Follow"),
    );
  }
}