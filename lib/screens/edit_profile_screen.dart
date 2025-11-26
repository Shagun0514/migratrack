import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/change_password_screen.dart';
import 'package:migraineflutter/services/api_service.dart';
import 'package:migraineflutter/services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Services
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  
  // Controllers for editable fields
  final TextEditingController _nameController = TextEditingController();
  
  // State for toggles
  bool _isPeriodTracking = true;
  bool _optInResearch = false;
  bool _optInEmails = true;
  
  // Loading and data states
  bool _isLoading = true;
  bool _isSaving = false;
  String? _email;
  String? _birthdate;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ===== LOAD PROFILE FROM BACKEND =====
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.getProfile();

      if (response['success'] == true && response['user'] != null) {
        final user = response['user'];
        
        setState(() {
          _nameController.text = user['name'] ?? '';
          _email = user['email'] ?? '';
          _birthdate = user['dateOfBirth'] ?? 'Not set';
          _isLoading = false;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to load profile: ${response['message']}')),
          );
        }
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ===== SAVE PROFILE TO BACKEND =====
  Future<void> _saveProfile() async {
  if (_nameController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Name cannot be empty')),
    );
    return;
  }

  setState(() {
    _isSaving = true;
  });

  try {
    final response = await _apiService.updateProfile(
      name: _nameController.text.trim(),
      birthdate: _birthdate,
      periodTracking: _isPeriodTracking,
    );

    if (!mounted) return;

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context, _nameController.text.trim());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${response['message'] ?? 'Failed to update profile'}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}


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

  // Helper for editable fields
  Widget _buildEditableField(String title, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 16)),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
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

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReadOnlyField('Email', _email ?? 'Loading...'),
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

            // ===== EDITABLE NAME FIELD =====
            _buildEditableField('Name', _nameController),
            const Divider(color: Colors.white24),
            
            // ===== EDITABLE BIRTHDATE WITH DATE PICKER =====
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Birthdate', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _birthdate ?? 'Not set',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[400]),
                ],
              ),
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().subtract(const Duration(days: 7300)),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: Theme.of(context).colorScheme.primary,
                          surface: Colors.grey[900]!,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null) {
                  setState(() {
                    _birthdate = '${picked.day}/${picked.month}/${picked.year}';
                  });
                }
              },
            ),
            const Divider(color: Colors.white24),

            // --- Period Tracking Toggle ---
            _buildSwitchTile('Should we ask about your period?', _isPeriodTracking, (newValue) {
              setState(() => _isPeriodTracking = newValue);
            }),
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Delete feature coming soon')),
                );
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
              onPressed: _isSaving ? null : _saveProfile,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Confirm', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

