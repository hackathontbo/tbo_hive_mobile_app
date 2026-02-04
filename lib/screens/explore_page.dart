import 'package:flutter/material.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // 1. UPDATED DATA MODEL: Added 'type' and 'views'
  final List<Map<String, dynamic>> _allPosts = [
    {
      "image": "https://picsum.photos/300/400?random=1",
      "location": "Paris, France",
      "type": "IMAGE",
      "views": "1.2k"
    },
    {
      "image": "https://picsum.photos/300/500?random=2",
      "location": "Tokyo, Japan",
      "type": "VIDEO",
      "views": "5.4k"
    },
    {
      "image": "https://picsum.photos/300/300?random=3",
      "location": "Maldives",
      "type": "360",
      "views": "890"
    },
    {
      "image": "https://picsum.photos/300/450?random=4",
      "location": "New York, USA",
      "type": "LIVE",
      "views": "12k"
    },
    {
      "image": "https://picsum.photos/300/350?random=5",
      "location": "Bali, Indonesia",
      "type": "VIDEO",
      "views": "3.1k"
    },
    {
      "image": "https://picsum.photos/300/400?random=6",
      "location": "London, UK",
      "type": "IMAGE",
      "views": "900"
    },
    {
      "image": "https://picsum.photos/300/500?random=7",
      "location": "Kyoto, Japan",
      "type": "360",
      "views": "2.2k"
    },
    {
      "image": "https://picsum.photos/300/400?random=8",
      "location": "Dubai, UAE",
      "type": "VIDEO",
      "views": "10k"
    },
  ];

  List<Map<String, dynamic>> get _filteredPosts {
    if (_searchQuery.isEmpty) {
      return _allPosts;
    }
    return _allPosts
        .where((post) => post['location']!
        .toString()
        .toLowerCase()
        .contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // --- Search Header (Same as before) ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: "Search location...",
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon:
                          const Icon(Icons.search, color: Colors.grey),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: Colors.grey),
                            onPressed: () => setState(() {
                              _searchController.clear();
                              _searchQuery = "";
                            }),
                          )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                        color: Colors.black, shape: BoxShape.circle),
                    child:
                    const Icon(Icons.tune, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),

            // --- Grid View ---
            Expanded(
              child: _filteredPosts.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _filteredPosts.length,
                itemBuilder: (context, index) {
                  return _buildPostCard(_filteredPosts[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    String type = post['type'];
    bool isVideo = type == "VIDEO";
    bool is360 = type == "360";
    bool isLive = type == "LIVE";

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        image: DecorationImage(
          image: NetworkImage(post['image']),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2))
        ],
      ),
      child: Stack(
        children: [
          // 1. Gradient Overlay (for text readability)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(15)),
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),

          // 2. Center Icons (Play Button for Video)
          if (isVideo)
            const Center(
              child: CircleAvatar(
                backgroundColor: Colors.black26,
                radius: 20,
                child: Icon(Icons.play_arrow, color: Colors.white, size: 24),
              ),
            ),

          // 3. Top Right Badge (360 or Live)
          if (is360)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white70),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.threed_rotation, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text("360°",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

          if (isLive)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red, // Classic Live Red
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text("LIVE",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ),

          // 4. Bottom Info (Location & Views)
          Positioned(
            bottom: 12,
            left: 10,
            right: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        post['location'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "${post['views']} views",
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8), fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.travel_explore, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "No posts found for \"$_searchQuery\"",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}