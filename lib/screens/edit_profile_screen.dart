import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/change_password_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // State for toggles
  bool _isPeriodTracking = true;
  bool _optInResearch = false;
  bool _optInEmails = true;

  // Helper for read-only fields
  Widget _buildReadOnlyField(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  // Helper for toggle switches
  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 16)),
      value: value,
      onChanged: onChanged,
      activeThumbColor: Theme.of(context).colorScheme.primary,
      contentPadding: EdgeInsets.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReadOnlyField('Email', 'me@email.com'), // Placeholder
            const Divider(color: Colors.white24),

            // --- Change Password ---
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Password', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('change password', style: TextStyle(color: theme.colorScheme.primary)),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
                );
              },
            ),
            const Divider(color: Colors.white24),

            _buildReadOnlyField('First Name', 'My Name'), // Placeholder
            const Divider(color: Colors.white24),
            _buildReadOnlyField('Surname', 'Optional'), // Placeholder
            const Divider(color: Colors.white24),

            // --- Period Tracking Toggle ---
            _buildSwitchTile('Should we ask about your period?', _isPeriodTracking, (newValue) {
              setState(() => _isPeriodTracking = newValue);
            }),
            const Divider(color: Colors.white24),
            
            _buildReadOnlyField('Birthdate', 'Optional'), // Placeholder
            const Divider(color: Colors.white24),

            // --- Other Toggles ---
            _buildSwitchTile('Opt-in for research', _optInResearch, (newValue) {
              setState(() => _optInResearch = newValue);
            }),
            _buildSwitchTile('Opt-in for emails and news', _optInEmails, (newValue) {
              setState(() => _optInEmails = newValue);
            }),
            const SizedBox(height: 30),

            // --- Delete Button ---
            TextButton.icon(
              icon: Icon(Icons.delete_outline, color: Colors.red[400]),
              label: Text(
                'Delete and start from scratch?',
                style: TextStyle(color: Colors.red[400]),
              ),
              onPressed: () {
                // Add delete logic
              },
            ),
            const SizedBox(height: 20),

            // --- Confirm Button ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                // Add save logic here
                Navigator.pop(context); // Go back
              },
              child: const Text('Confirm', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}