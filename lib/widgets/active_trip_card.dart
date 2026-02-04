import 'package:flutter/material.dart';
import 'trip_details_sheet.dart'; // <--- MAKE SURE THIS IMPORT IS CORRECT

class ActiveTripCard extends StatelessWidget {
  const ActiveTripCard({super.key});

  // --- MOCK DATA FOR CAROUSEL ---
  static final List<Map<String, dynamic>> _trips = [
    {
      "city": "Kyoto, Japan",
      "temp": "18°C",
      "chips": [
        {"icon": Icons.restaurant, "title": "Ramen St.", "sub": "0.5km", "highlight": true},
        {"icon": Icons.temple_buddhist, "title": "Kinkaku-ji", "sub": "2.0km", "highlight": false},
        {"icon": Icons.hotel, "title": "My Hotel", "sub": "View 360°", "highlight": true},
      ]
    },
    {
      "city": "Paris, France",
      "temp": "12°C",
      "chips": [
        {"icon": Icons.museum, "title": "Louvre", "sub": "Ticket Ready", "highlight": true},
        {"icon": Icons.local_cafe, "title": "Le Café", "sub": "1.2km", "highlight": false},
      ]
    },
    {
      "city": "New York, USA",
      "temp": "22°C",
      "chips": [
        {"icon": Icons.park, "title": "Central Pk", "sub": "Morning Run", "highlight": false},
        {"icon": Icons.theater_comedy, "title": "Broadway", "sub": "7:00 PM", "highlight": true},
      ]
    },
  ];

  // --- FIXED: This function now actually opens the sheet ---
  void _showTripDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows full height
      backgroundColor: Colors.transparent, // Allows rounded corners
      builder: (context) => const TripDetailsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: _trips.length,
        itemBuilder: (context, index) {
          final trip = _trips[index];
          return _buildSingleTripCard(context, trip);
        },
      ),
    );
  }

  Widget _buildSingleTripCard(BuildContext context, Map<String, dynamic> trip) {
    return GestureDetector(
      onTap: () => _showTripDetails(context),
      child: Container(
        width: 320,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("CURRENT TRIP",
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 4),
                    Text(trip['city'],
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(trip['temp'], style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                )
              ],
            ),
            const Spacer(),

            // Scrollable Chips Inside the Card
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: (trip['chips'] as List).map<Widget>((chip) {
                  return _buildItineraryChip(
                      chip['icon'],
                      chip['title'],
                      chip['sub'],
                      chip['highlight']
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 15),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showTripDetails(context), // Connects the button
                icon: const Icon(Icons.map, size: 18),
                label: const Text("View Itinerary"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildItineraryChip(IconData icon, String title, String subtitle, bool isHighlight) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlight ? Colors.blueAccent.withOpacity(0.2) : Colors.white12,
        borderRadius: BorderRadius.circular(12),
        border: isHighlight
            ? Border.all(color: Colors.blueAccent.withOpacity(0.5))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}