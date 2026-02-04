import 'package:flutter/material.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // --- MOCK DATA ---
  final List<Map<String, dynamic>> _upcomingTrips = [
    {
      "type": "FLIGHT",
      "title": "NYC to Tokyo",
      "subtitle": "JAL 502 • Economy",
      "date": "15 Oct, 10:30 AM",
      "status": "Confirmed",
      "image": "https://picsum.photos/200/200?random=1",
      "price": "\$1,200"
    },
    {
      "type": "HOTEL",
      "title": "Shibuya Excel Hotel",
      "subtitle": "2 Nights • 1 Room",
      "date": "16 Oct - 18 Oct",
      "status": "Confirmed",
      "image": "https://picsum.photos/200/200?random=2",
      "price": "\$450"
    },
    {
      "type": "PACKAGE",
      "title": "Tokyo Disneyland Pass",
      "subtitle": "Full Day Access + Lunch",
      "date": "17 Oct",
      "status": "Processing",
      "image": "https://picsum.photos/200/200?random=3",
      "price": "\$150"
    },
  ];

  final List<Map<String, dynamic>> _pastTrips = [
    {
      "type": "FLIGHT",
      "title": "London to NYC",
      "subtitle": "BA 117 • Business",
      "date": "10 Jan, 2024",
      "status": "Completed",
      "image": "https://picsum.photos/200/200?random=4",
      "price": "\$3,200"
    },
    {
      "type": "HOTEL",
      "title": "The Ritz London",
      "subtitle": "5 Nights • King Suite",
      "date": "05 Jan - 10 Jan",
      "status": "Completed",
      "image": "https://picsum.photos/200/200?random=5",
      "price": "\$4,500"
    },
    {
      "type": "FLIGHT",
      "title": "NYC to London",
      "subtitle": "BA 112 • Business",
      "date": "05 Jan, 2024",
      "status": "Completed",
      "image": "https://picsum.photos/200/200?random=6",
      "price": "\$3,200"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "My Trips",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: "Upcoming"),
            Tab(text: "History"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTripList(_upcomingTrips, isHistory: false),
          _buildTripList(_pastTrips, isHistory: true),
        ],
      ),
    );
  }

  Widget _buildTripList(List<Map<String, dynamic>> trips, {required bool isHistory}) {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.airplane_ticket_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              "No trips found",
              style: TextStyle(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      // Add padding at bottom for the floating nav bar
      itemCount: trips.length + 1,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == trips.length) {
          return const SizedBox(height: 80); // Bottom spacer
        }
        return _buildTripCard(trips[index], isHistory);
      },
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip, bool isHistory) {
    IconData icon;
    Color iconColor;
    Color iconBg;

    // Determine Icons based on Type
    switch (trip['type']) {
      case 'FLIGHT':
        icon = Icons.flight_takeoff;
        iconColor = Colors.blue;
        iconBg = Colors.blue.withOpacity(0.1);
        break;
      case 'HOTEL':
        icon = Icons.hotel;
        iconColor = Colors.orange;
        iconBg = Colors.orange.withOpacity(0.1);
        break;
      case 'PACKAGE':
        icon = Icons.beach_access;
        iconColor = Colors.purple;
        iconBg = Colors.purple.withOpacity(0.1);
        break;
      default:
        icon = Icons.confirmation_number;
        iconColor = Colors.grey;
        iconBg = Colors.grey.withOpacity(0.1);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Top Section (Image & Details)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(trip['image']),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: iconBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(icon, size: 14, color: iconColor),
                                const SizedBox(width: 4),
                                Text(
                                  trip['type'],
                                  style: TextStyle(
                                    color: iconColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            trip['price'],
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        trip['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trip['subtitle'],
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Divider
          Divider(height: 1, color: Colors.grey[200]),

          // 3. Bottom Section (Date & Status)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 6),
                    Text(
                      trip['date'],
                      style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                _buildStatusBadge(trip['status'], isHistory),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isHistory) {
    Color color;
    Color bg;

    if (isHistory) {
      color = Colors.grey;
      bg = Colors.grey.withOpacity(0.1);
    } else {
      switch (status) {
        case 'Confirmed':
          color = Colors.green;
          bg = Colors.green.withOpacity(0.1);
          break;
        case 'Processing':
          color = Colors.orange;
          bg = Colors.orange.withOpacity(0.1);
          break;
        case 'Cancelled':
          color = Colors.red;
          bg = Colors.red.withOpacity(0.1);
          break;
        default:
          color = Colors.blue;
          bg = Colors.blue.withOpacity(0.1);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}