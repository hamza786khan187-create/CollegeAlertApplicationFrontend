import "package:college_alert_application/events_list_screen.dart";
import 'package:flutter/material.dart';

import "package:college_alert_application/custom_ widgets/app_theme.dart";

import "package:college_alert_application/profile_screen.dart";

import "package:college_alert_application/auth/auth_provider.dart";

import "package:college_alert_application/categories_screen.dart";

import "package:college_alert_application/notifications_screen.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _screens = const [
    EventsListScreen(),
    CategoriesScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.category_outlined), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      backgroundColor: AppColors.background,
    );
  }
}