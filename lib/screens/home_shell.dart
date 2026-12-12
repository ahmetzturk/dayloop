import 'package:flutter/material.dart';

import 'package:dayloop/screens/notes/notes_screen.dart';
import 'package:dayloop/screens/routines/routines_screen.dart';
import 'package:dayloop/screens/settings/settings_screen.dart';
import 'package:dayloop/screens/tasks/tasks_screen.dart';
import 'package:dayloop/screens/today/today_screen.dart';
import 'package:dayloop/utils/strings.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  // Sıra, alt menüdeki sekmelerin sırasıyla aynı olmalı
  static const List<Widget> _screens = [
    TodayScreen(),
    TasksScreen(),
    NotesScreen(),
    RoutinesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      // IndexedStack sekme değişince ekranların durumunu korur
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        // Simgeler ilk sunumdaki taslaklardan: seçili sekmede dolu simge
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: s.today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.check_box_outlined),
            selectedIcon: const Icon(Icons.check_box),
            label: s.tasks,
          ),
          NavigationDestination(
            icon: const Icon(Icons.description_outlined),
            selectedIcon: const Icon(Icons.description),
            label: s.notes,
          ),
          NavigationDestination(
            icon: const Icon(Icons.refresh),
            selectedIcon: const Icon(Icons.refresh),
            label: s.routines,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: s.settings,
          ),
        ],
      ),
    );
  }
}
