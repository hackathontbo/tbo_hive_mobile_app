import 'package:flutter/material.dart';
import '../widgets/chat_screen_list.dart';
import '../widgets/notification_sheet.dart';
import '../widgets/search_people_sheet.dart';
import '../widgets/stories_section.dart';
import '../widgets/ai_search_bar.dart';
import '../widgets/active_trip_card.dart';
import '../widgets/social_post.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final bool _hasActiveTrip = true;

  @override
  Widget build(BuildContext context) {
    // Note: No Scaffold here, as MainScreen provides the scaffold structure
    // However, if we want the App Bar to scroll, we can keep a Scaffold body structure
    // but REMOVE the bottomNavigationBar property.

    return Scaffold(
      backgroundColor: Colors.transparent, // Let parent background show
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: false,
              snap: true,
              title: Image.asset(
                "assets/images/tbo_logo.png",
                height: 80,
                width: 100,
              ),
              // ... inside HomePage build method ...
              actions: [
                // 1. NEW: Search People Button
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const SearchPeopleSheet(), // <--- Calls the new widget
                    );
                  },
                ),

                // 2. Existing Notification Button
                IconButton(
                    icon: const Icon(Icons.notifications_none_rounded),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const NotificationSheet(),
                      );
                    }
                ),

                // 3. Existing Chat Button
                IconButton(
                  icon: const Icon(Icons.send_rounded),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatListScreen()));
                  },
                ),
              ],
            ),
            const SliverToBoxAdapter(child: StoriesSection()),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                child: AISearchBar(),
              ),
            ),
            if (_hasActiveTrip) const SliverToBoxAdapter(child: ActiveTripCard()),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) => SocialPost(index: index),
                childCount: 5,
              ),
            ),
            // Padding for the floating nav bar
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}