import 'package:flutter/material.dart';

class TripDetailsSheet extends StatelessWidget {
  const TripDetailsSheet({super.key});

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
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              // 1. Hero Image Header
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        image: DecorationImage(
                          image: NetworkImage("https://picsum.photos/800/400?random=101"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Kyoto, Japan",
                              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, color: Colors.white70, size: 14),
                              const SizedBox(width: 6),
                              Text("Oct 15 - Oct 20", style: TextStyle(color: Colors.white.withOpacity(0.9))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Timeline Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Text("Today's Itinerary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  _buildTimelineItem("09:00 AM", "Breakfast at Nishiki Market", "Local Food", Icons.coffee, isCompleted: true),
                  _buildTimelineItem("10:30 AM", "Kinkaku-ji (Golden Pavilion)", "Sightseeing", Icons.temple_buddhist, isCompleted: false, isCurrent: true),
                  _buildTimelineItem("01:00 PM", "Lunch at Ramen Sen", "Reservation confirmed", Icons.restaurant, isCompleted: false),
                  _buildTimelineItem("03:00 PM", "Fushimi Inari Taisha", "Hiking", Icons.landscape, isCompleted: false),
                ]),
              ),

              // 3. AI Suggestions Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
                          SizedBox(width: 8),
                          Text("Suggested for You", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text("See All", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 180,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20, right: 10),
                    children: [
                      _buildSuggestionCard("Bamboo Forest", "Nature • 4.5km", "https://picsum.photos/200/200?random=102"),
                      _buildSuggestionCard("Gion District", "Culture • 1.2km", "https://picsum.photos/200/200?random=103"),
                      _buildSuggestionCard("Tea Ceremony", "Experience • 0.8km", "https://picsum.photos/200/200?random=104"),
                    ],
                  ),
                ),
              ),

              // ============================================================
              // 4. NEW: CURRENT EVENTS SECTION
              // ============================================================

              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 15),
                  child: Text("Happening Now", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildEventCard(
                        "Gion Matsuri Festival",
                        "Oct 16 • 6:00 PM",
                        "Traditional Parade & Street Food",
                        "https://picsum.photos/400/200?random=201"
                    ),
                    _buildEventCard(
                        "Kodai-ji Night Light Up",
                        "Oct 15 - Oct 25",
                        "Autumn Illumination Event",
                        "https://picsum.photos/400/200?random=202"
                    ),
                    _buildEventCard(
                        "Live Jazz at Blue Note",
                        "Tonight • 9:00 PM",
                        "Special Guest Performance",
                        "https://picsum.photos/400/200?random=203"
                    ),
                  ]),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 50)), // Bottom Padding
            ],
          ),
        );
      },
    );
  }

  // --- Helper Widgets ---

  Widget _buildEventCard(String title, String date, String subtitle, String imgUrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          // Event Image
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            child: Image.network(imgUrl, width: 100, height: 100, fit: BoxFit.cover),
          ),

          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      date.toUpperCase(),
                      style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 4),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Text("Get Tickets", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                      Icon(Icons.arrow_forward, size: 14, color: Colors.black),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // ... (Keep existing _buildTimelineItem and _buildSuggestionCard methods here) ...
  Widget _buildTimelineItem(String time, String title, String subtitle, IconData icon, {bool isCompleted = false, bool isCurrent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 70,
              child: Text(time, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[600], fontSize: 12)),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? Colors.blue : (isCompleted ? Colors.green.withOpacity(0.2) : Colors.grey[100]),
                border: isCurrent ? Border.all(color: Colors.blue.withOpacity(0.3), width: 4) : null,
              ),
              child: Icon(icon, size: 20, color: isCurrent ? Colors.white : (isCompleted ? Colors.green : Colors.grey)),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isCurrent ? Colors.blue.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isCurrent ? Colors.blue.withOpacity(0.3) : Colors.grey[200]!),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isCurrent ? Colors.blue[800] : Colors.black87)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(String title, String subtitle, String imgUrl) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(imgUrl, fit: BoxFit.cover, width: double.infinity),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}