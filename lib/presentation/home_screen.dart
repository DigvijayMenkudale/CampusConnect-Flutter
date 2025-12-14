import 'package:flutter/material.dart';
import '../data/auth_service.dart';
import 'notices_screen.dart';
import 'announcements_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final AuthService _auth = AuthService();

  // Navigation tabs → pages
  final List<Widget> pages = const [
    NoticesScreen(), // Notices
    AnnouncementsScreen(), // Events
    AnnouncementsScreen(), // Announcements
    ProfileScreen(), // Profile
  ];

  /// 🔥 FINAL WORKING LOGOUT FUNCTION
  Future<void> _logout() async {
    await _auth.signOut();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil("/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            labelType: NavigationRailLabelType.all,
            minWidth: 220,
            leading: Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 8),
              child: Row(
                children: const [
                  Icon(
                    Icons.house_outlined,
                    color: Color(0xFF2B6EE6),
                    size: 26,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'CampusConnect',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            onDestinationSelected: (i) {
              setState(() => _selectedIndex = i);
            },
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.campaign_outlined),
                label: Text('Notices'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.event_outlined),
                label: Text('Events'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.announcement_outlined),
                label: Text('Announcements'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline),
                label: Text('Profile'),
              ),
            ],
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Divider(),
                TextButton.icon(
                  onPressed: _logout, // ✔ works now
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
    );
  }
}
