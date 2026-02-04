import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- MOCK DATA ---
  String _name = "Alex Traveler";
  String _bio = "✈️ Explorer | 📸 Photographer\n📍 Currently in Japan 🇯🇵\n👇 Check out my latest vlog!";
  final String _profileImage = "https://i.pravatar.cc/300?img=12"; // High-res avatar

  // Highlights (Old Stories)
  final List<Map<String, String>> _highlights = [
    {"title": "Japan", "img": "https://picsum.photos/200/200?random=1"},
    {"title": "Bali", "img": "https://picsum.photos/200/200?random=2"},
    {"title": "Food", "img": "https://picsum.photos/200/200?random=3"},
    {"title": "Hiking", "img": "https://picsum.photos/200/200?random=4"},
    {"title": "NYC", "img": "https://picsum.photos/200/200?random=5"},
  ];

  // User Posts
  final List<String> _posts = List.generate(
      12, (index) => "https://picsum.photos/400/400?random=${index + 10}");

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _editProfile() {
    // In a real app, navigate to an edit form or show a dialog
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Update Bio", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: TextEditingController(text: _bio),
              maxLines: 3,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              onSubmitted: (val) {
                setState(() => _bio = val);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context), // Logic to save
                child: const Text("Save"),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(_name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.add_box_outlined, color: Colors.black), onPressed: () {}),
          IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Avatar & Stats Row
                    Row(
                      children: [
                        // Avatar with Edit Badge
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: NetworkImage(_profileImage),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  // Logic to pick image
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        // Stats
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem("Posts", "12"),
                              _buildStatItem("Followers", "1.2k"),
                              _buildStatItem("Following", "180"),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // 2. Bio Section
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(_bio, style: const TextStyle(fontSize: 14)),
                    ),

                    // 3. Edit Profile Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _editProfile,
                            style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: const Text("Edit Profile", style: TextStyle(color: Colors.black)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: const Text("Share Profile", style: TextStyle(color: Colors.black)),
                          ),
                        ),
                      ],
                    ),

                    // 4. Highlights (Old Stories)
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 90,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _highlights.length + 1, // +1 for "New"
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            // "New Highlight" Button
                            return Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.grey[300]!)),
                                    child: const Icon(Icons.add, size: 24),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text("New", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            );
                          }
                          final item = _highlights[index - 1];
                          return Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage: NetworkImage(item['img']!),
                                ),
                                const SizedBox(height: 4),
                                Text(item['title']!, style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Column(
          children: [
            // Tab Bar
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.black,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(icon: Icon(Icons.grid_on)),
                Tab(icon: Icon(Icons.person_pin_outlined)),
              ],
            ),
            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // 1. Grid View of Posts
                  GridView.builder(
                    padding: const EdgeInsets.only(top: 2),
                    itemCount: _posts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemBuilder: (context, index) {
                      return Image.network(_posts[index], fit: BoxFit.cover);
                    },
                  ),
                  // 2. Tagged Posts Placeholder
                  const Center(child: Text("No tagged posts yet")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String count) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}