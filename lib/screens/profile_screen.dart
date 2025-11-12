import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/login_screen.dart'; // For logout
// Import your other settings pages here if you build them
// import 'package:migraineflutter/screens/edit_profile_screen.dart'; 

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String userEmail; // 1. Add userEmail

  const ProfileScreen({
    super.key,
    required this.userName, // 2. Make them required
    required this.userEmail,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // --- 1. Background Gradient ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png', // Your gradient image
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- 2. Main UI (Header + Scrollable Body) ---
          Column(
            children: [
              // --- Part 1: The Fixed Header with User Info ---
              _buildHeaderWithUserInfo(context, theme, size),

              // --- Part 2: The Scrollable Body with Menu Items ---
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Profile Options ---
                        _buildProfileMenuItem(
                          theme: theme,
                          icon: Icons.settings_outlined,
                          title: 'App settings',
                          onTap: () {
                            // Example:
                            // Navigator.push(context, MaterialPageRoute(builder: (context) => AppSettingsScreen()));
                          },
                        ),
                        const SizedBox(height: 15),
                        _buildProfileMenuItem(
                          theme: theme,
                          icon: Icons.contact_support_outlined,
                          title: 'Contact us',
                          onTap: () {},
                        ),
                        const SizedBox(height: 15),
                        _buildProfileMenuItem(
                          theme: theme,
                          icon: Icons.warning_amber_outlined,
                          title: 'Report adverse event',
                          onTap: () {},
                        ),
                        const SizedBox(height: 30),

                        // --- Logout Button ---
                        _buildProfileMenuItem(
                          theme: theme,
                          icon: Icons.logout,
                          title: 'Logout',
                          isLogout: true, // Special styling
                          onTap: () {
                            // Navigate to Login Screen and remove all other screens
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const LoginScreen()),
                              (Route<dynamic> route) => false, // Clears the stack
                            );
                          },
                        ),
                        const SizedBox(height: 50), // Bottom padding
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Helper Widget for the Fixed Header with User Info ---
  Widget _buildHeaderWithUserInfo(BuildContext context, ThemeData theme, Size size) {
    const double headerHeight = 250.0;
    return SizedBox(
      height: headerHeight,
      width: size.width,
      child: Stack(
        children: [
          Image.asset(
            'assets/images/blue_header_curve.png',
            width: size.width,
            fit: BoxFit.fitWidth,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Column(
                children: [
                  // --- App Bar Row (Menu and Notification) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none, color: Colors.white, size: 30),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- User Profile Section ---
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        backgroundImage: AssetImage('assets/images/placeholder_profile.png'), // Using your logo as a placeholder
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 3. Display dynamic userName
                            Text(
                              widget.userName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // 4. Display dynamic userEmail
                            Text(
                              widget.userEmail,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white, size: 28),
                        onPressed: () {
                          // You can navigate to your edit_profile_screen.dart here
                          // Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen()));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widget for Profile Menu Items (Card Style) ---
  Widget _buildProfileMenuItem({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
          child: Row(
            children: [
              Icon(
                icon,
                color: isLogout ? Colors.red : theme.primaryColor,
                size: 28,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isLogout ? Colors.red : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: isLogout ? Colors.red : Colors.grey[400],
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}