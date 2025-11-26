import 'package:flutter/material.dart';
import 'package:migraineflutter/models/daily_log.dart';
import 'package:migraineflutter/screens/home_screen.dart';
import 'package:migraineflutter/screens/reports_screen.dart';
import 'package:migraineflutter/screens/profile_screen.dart';
import 'package:migraineflutter/screens/add_attack_screen.dart';
import 'package:migraineflutter/screens/chatbot_screen.dart';

class AppShell extends StatefulWidget {
  final String userName;
  final String userEmail;

  const AppShell({
    Key? key,
    required this.userName,
    required this.userEmail,
  }) : super(key: key);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  // --- Central App Data ---
  final Map<DateTime, DailyLog> _dailyLogs = {};
  final Map<DateTime, DateTimeRange> _savedMigraines = {};

  // --- Update Functions ---
  void _updateDailyLog(DateTime date, DailyLog log) {
    final dateKey = DateTime(date.year, date.month, date.day);
    setState(() {
      _dailyLogs[dateKey] = log;
    });
  }

  void _saveNewAttack(DateTimeRange attackRange) {
    setState(() {
      for (int i = 0;
          i <= attackRange.end.difference(attackRange.start).inDays;
          i++) {
        final dateKey = DateTime(
          attackRange.start.year,
          attackRange.start.month,
          attackRange.start.day + i,
        );
        _savedMigraines[dateKey] = attackRange;
      }
    });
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
        builder: (context) => AddAttackScreen(
          dailyLogs: _dailyLogs,
          savedAttacks: _savedMigraines,
          onSaveAttack: _saveNewAttack,
        ),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetOptions = <Widget>[
      HomeScreen(
        userName: widget.userName,
        dailyLogs: _dailyLogs,
        updateDailyLog: _updateDailyLog,
        savedAttacks: _savedMigraines,
      ),
      ReportsScreen(key: const PageStorageKey('ReportsScreen')),
      ChatbotScreen(
        key: const PageStorageKey('ChatbotScreen'),
        dailyLogs: _dailyLogs,
        savedAttacks: _savedMigraines,
      ),
      ProfileScreen(
        key: const PageStorageKey('ProfileScreen'),
        userName: widget.userName,
        userEmail: widget.userEmail,
      ),
    ];

    return Scaffold(
      body: widgetOptions[_selectedIndex],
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
            const SizedBox(width: 40), // space for FAB
            _buildNavIcon(
                icon: Icons.chat_bubble_outline, label: 'Chatbot', index: 2),
            _buildNavIcon(
                icon: Icons.person_outline, label: 'Profile', index: 3),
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
    final Color color =
        isSelected ? Theme.of(context).primaryColor : Colors.grey[400]!;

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
