import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/home_screen.dart';
import 'package:migraineflutter/screens/reports_screen.dart';
import 'package:migraineflutter/screens/profile_screen.dart'; // We're updating this
import 'package:migraineflutter/screens/add_attack_screen.dart';

class AppShell extends StatefulWidget {
  final String userName;
  const AppShell({super.key, required this.userName});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      HomeScreen(userName: widget.userName),
      ReportsScreen(),
      // --- THIS IS THE CHANGE ---
      // Pass the user's name to the ProfileScreen
      ProfileScreen(userName: widget.userName),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openAddAttackScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAttackScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddAttackScreen,
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            IconButton(
              icon: Icon(Icons.home_filled, size: 28),
              color: _selectedIndex == 0
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              onPressed: () => _onItemTapped(0),
            ),
            IconButton(
              icon: Icon(Icons.bar_chart_outlined, size: 28),
              color: _selectedIndex == 1
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              onPressed: () => _onItemTapped(1),
            ),
            IconButton(
              icon: Icon(Icons.person_outline, size: 28),
              color: _selectedIndex == 2
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              onPressed: () => _onItemTapped(2),
            ),
          ],
        ),
      ),
    );
  }
}