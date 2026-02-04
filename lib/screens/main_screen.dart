import 'package:flutter/material.dart';
import 'package:tbo_app/screens/profile_page.dart';
import 'package:tbo_app/screens/trips_page.dart';
import 'create_screen.dart';
import 'home_page.dart';
import 'explore_page.dart';
// Import other screens like Create, Trips, Profile when you create them
// import 'create_page.dart';
// import 'trips_page.dart';
// import 'profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // List of screens corresponding to the navigation items
  final List<Widget> _screens = [
    const HomePage(),
    const ExplorePage(),
    const Center(child: Text("Create Screen Placeholder")), // Replace later
    const TripsPage(),
    const ProfilePage(),
  ];

  final List<Map<String, dynamic>> _navItems = [
    {"icon": Icons.home_outlined, "activeIcon": Icons.home, "label": "Home"},
    {"icon": Icons.map_outlined, "activeIcon": Icons.map, "label": "Explore"},
    {"icon": Icons.add_circle_outline, "activeIcon": Icons.add_circle, "label": "Create"},
    {"icon": Icons.airplane_ticket_outlined, "activeIcon": Icons.airplane_ticket, "label": "Trips"},
    {"icon": Icons.person_outline, "activeIcon": Icons.person, "label": "Profile"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Important for floating effect
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildFloatingNavBar(),
    );
  }

  Widget _buildFloatingNavBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_navItems.length, (index) {
          final item = _navItems[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              if (item['label'] == "Create") {
                // Open Full Screen Camera Modal
                Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(builder: (context) => const CreateScreen()),
                );
              } else {
                // Normal Tab Switch
                setState(() {
                  _selectedIndex = index;
                });
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutQuad,
              padding: EdgeInsets.symmetric(
                  horizontal: isSelected ? 16 : 8, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black.withOpacity(0.05) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected ? item['activeIcon'] : item['icon'],
                    size: 24,
                    color: isSelected ? Colors.black : Colors.grey[500],
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    Text(item['label'],
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}