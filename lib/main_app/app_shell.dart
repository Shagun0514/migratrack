import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/home_screen.dart';
import 'package:migraineflutter/screens/reports_screen.dart';
import 'package:migraineflutter/screens/profile_screen.dart';
import 'package:migraineflutter/screens/add_attack_screen.dart';
import 'package:migraineflutter/screens/chatbot_screen.dart';

class AppShell extends StatefulWidget {
  final String userName;
  final String userEmail; // 1. Add userEmail

  const AppShell({
    super.key, 
    required this.userName, 
    required this.userEmail, // 2. Make it required
  });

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
      ReportsScreen(key: PageStorageKey('ReportsScreen')),
      ChatbotScreen(key: PageStorageKey('ChatbotScreen')),
      
      // 3. Pass BOTH name and email to ProfileScreen
      ProfileScreen(
        key: PageStorageKey('ProfileScreen'), 
        userName: widget.userName,
        userEmail: widget.userEmail,
      ),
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
      body: _widgetOptions[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddAttackScreen,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 8.0,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _buildNavIcon(icon: Icons.home, label: 'Home', index: 0),
            _buildNavIcon(icon: Icons.bar_chart, label: 'Analysis', index: 1),
            const SizedBox(width: 40), 
            _buildNavIcon(icon: Icons.chat_bubble_outline, label: 'Chatbot', index: 2),
            _buildNavIcon(icon: Icons.person_outline, label: 'Profile', index: 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool isSelected = _selectedIndex == index;
    final Color color = isSelected ? Theme.of(context).primaryColor : Colors.grey[400]!;
    
    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(30),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28, color: color),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}