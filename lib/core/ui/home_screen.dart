import 'package:flutter/material.dart';

import '../../features/catalogue/catalogue_screen.dart';
import '../../features/account/settings/settings_screen.dart';
import '../../features/shelf/shelf_badge.dart';
import '../../features/shelf/shelf_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _select(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(const ['Reading Shelf', 'My shelf', 'Settings'][_tab]),
    ),
    body: SafeArea(
      bottom: false,
      child: IndexedStack(
        index: _tab,
        children: [
          const CatalogueScreen(),
          ShelfScreen(onBrowse: () => _select(0)),
          const SettingsScreen(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _select,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.auto_stories_outlined),
          selectedIcon: Icon(Icons.auto_stories),
          label: 'Catalogue',
        ),
        NavigationDestination(
          icon: ShelfBadge(selected: false),
          selectedIcon: ShelfBadge(selected: true),
          label: 'My shelf',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    ),
  );
}
