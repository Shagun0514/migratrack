import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/edit_profile_screen.dart';
import 'package:migraineflutter/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  // 1. Accept the userName
  final String userName;
  const ProfileScreen({super.key, required this.userName});

  // 2. Helper to build list tiles
  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool hasArrow = true,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.white),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: hasArrow ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        // Remove the back arrow
        automaticallyImplyLeading: false,
        // We set the title to nothing, the header acts as the title
        title: null,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- 3. Profile Header ---
            ListTile(
              leading: const CircleAvatar(
                radius: 25,
                // Placeholder icon
                child: Icon(Icons.person),
              ),
              title: Text(
                userName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('Adjust your profile'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Navigate to the Edit Profile screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfileScreen(),
                  ),
                );
              },
            ),

            const Divider(color: Colors.white24, height: 30),

            // --- 4. Main Settings List ---
            _buildListTile(
              context,
              icon: Icons.settings_outlined,
              title: 'App settings',
              onTap: () {
                /* Add navigation later */
              },
            ),
            _buildListTile(
              context,
              icon: Icons.mail_outline,
              title: 'Contact us',
              onTap: () {
                /* Add navigation later */
              },
            ),
            _buildListTile(
              context,
              // --- THIS WAS THE FIX ---
              icon: Icons.warning_amber_rounded,
              title: 'Report adverse event',
              onTap: () {
                /* Add navigation later */
              },
            ),

            const Divider(color: Colors.white24, height: 30),

            // --- 5. Logout Button ---
            _buildListTile(
              context,
              icon: Icons.logout,
              title: 'Logout',
              hasArrow: false,
              iconColor: Colors.red[400],
              onTap: () {
                // Navigate to Login Screen and remove all other screens
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false, // This clears the stack
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
