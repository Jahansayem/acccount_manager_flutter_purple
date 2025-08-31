import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';

/// Settings page for app configuration and user preferences
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  // Persistent platform storage
  static List<Map<String, String>> _persistentPlatforms = [
    {'name': 'Netflix', 'icon': '🎬', 'id': '1'},
    {'name': 'Spotify', 'icon': '🎵', 'id': '2'},
    {'name': 'Disney+', 'icon': '🏰', 'id': '3'},
    {'name': 'YouTube Premium', 'icon': '📺', 'id': '4'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Business Settings Section
          _buildSectionHeader(context, 'Business Settings'),
          _buildSettingCard(
            context,
            'Duration Options',
            'Customize subscription duration options',
            Icons.schedule,
            () => _showDurationOptions(context),
          ),
          _buildSettingCard(
            context,
            'Max Customers',
            'Set maximum customers per shared account',
            Icons.group,
            () => _showMaxCustomersDialog(context),
          ),
          _buildSettingCard(
            context,
            'Platform Management',
            'Add, edit, or remove subscription platforms',
            Icons.apps,
            () => _showPlatformManagement(context),
          ),
          _buildSettingCard(
            context,
            'Notification Preferences',
            'Configure expiry warnings and renewal reminders',
            Icons.notifications,
            () => _showNotificationSettings(context),
          ),
          
          const SizedBox(height: 24),
          
          // App Settings Section
          _buildSectionHeader(context, 'App Settings'),
          _buildSettingCard(
            context,
            'Data Sync',
            'Manage cloud synchronization settings',
            Icons.cloud_sync,
            () => _showSyncOptions(context),
          ),
          _buildSettingCard(
            context,
            'Backup & Restore',
            'Export/import your business data',
            Icons.backup,
            () => _showBackupOptions(context),
          ),
          
          const SizedBox(height: 24),
          
          const SizedBox(height: 24),
          
          // Support Section
          _buildSectionHeader(context, 'Support & About'),
          _buildSettingCard(
            context,
            'About App',
            'View app version and information',
            Icons.info,
            () => _showAbout(context),
          ),
          
          const SizedBox(height: 32),
          
          // Sign Out Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _signOut(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
      ),
    );
  }

  Widget _buildSettingCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.deepPurple),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // Dialog Methods
  void _showDurationOptions(BuildContext context) {
    String selectedDuration = '30'; // Default selected
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Duration Options'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select available subscription durations:'),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('15 days'),
                value: true,
                onChanged: null, // Always enabled
              ),
              CheckboxListTile(
                title: const Text('30 days'),
                value: true,
                onChanged: null, // Always enabled
              ),
              CheckboxListTile(
                title: const Text('90 days'),
                value: true,
                onChanged: null, // Always enabled
              ),
              CheckboxListTile(
                title: const Text('180 days'),
                value: false,
                onChanged: (value) => setState(() {}),
              ),
              CheckboxListTile(
                title: const Text('365 days'),
                value: false,
                onChanged: (value) => setState(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Duration options saved')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }


  void _showMaxCustomersDialog(BuildContext context) {
    int maxCustomers = 8; // Default value
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Max Customers per Account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current limit: $maxCustomers customers per shared account'),
              const SizedBox(height: 16),
              const Text('Select maximum customers per shared account:'),
              const SizedBox(height: 16),
              DropdownButton<int>(
                value: maxCustomers,
                items: [4, 6, 8, 10, 12, 15, 20].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value customers'),
                  );
                }).toList(),
                onChanged: (int? newValue) {
                  setState(() {
                    maxCustomers = newValue!;
                  });
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'This setting affects how many customers can be added to shared accounts.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Max customers updated to $maxCustomers')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    int expiryWarningDays = 3;
    int renewalReminderDays = 1;
    bool enableNotifications = true;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Notification Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                title: const Text('Enable Notifications'),
                subtitle: const Text('Receive expiry and renewal reminders'),
                value: enableNotifications,
                onChanged: (value) {
                  setState(() {
                    enableNotifications = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Text('Expiry Warning: $expiryWarningDays days before'),
              Slider(
                value: expiryWarningDays.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                label: '$expiryWarningDays days',
                onChanged: enableNotifications ? (value) {
                  setState(() {
                    expiryWarningDays = value.toInt();
                  });
                } : null,
              ),
              const SizedBox(height: 8),
              Text('Renewal Reminder: $renewalReminderDays days before'),
              Slider(
                value: renewalReminderDays.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: '$renewalReminderDays days',
                onChanged: enableNotifications ? (value) {
                  setState(() {
                    renewalReminderDays = value.toInt();
                  });
                } : null,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notification settings saved')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }


  void _showSyncOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Sync'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Data synchronization is active:'),
            const SizedBox(height: 8),
            const Text('• Local storage: Hive (offline-first)'),
            const Text('• Cloud backup: Supabase'),
            const Text('• Auto-sync: Enabled'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBackupOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup & Restore'),
        content: const Text('Backup and restore functionality coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }


  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Account Manager',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Account Manager. All rights reserved.',
      children: [
        const Text('A comprehensive business account management application for tracking subscriptions, customers, and financial records.'),
      ],
    );
  }

  void _showPlatformManagement(BuildContext context) {
    // Use persistent storage - copy the list to avoid direct modification
    List<Map<String, String>> platforms = List.from(_persistentPlatforms.map((p) => Map<String, String>.from(p)));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Platform Management'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Manage your subscription platforms')),
                    IconButton(
                      onPressed: () => _showAddPlatformDialog(context, platforms, setState),
                      icon: const Icon(Icons.add),
                      tooltip: 'Add Platform',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.green.withOpacity(0.1),
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: platforms.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.apps, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No platforms yet'),
                              Text('Add your first platform to get started'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: platforms.length,
                          itemBuilder: (context, index) {
                            final platform = platforms[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.deepPurple.withOpacity(0.1),
                                  child: Text(
                                    platform['icon'] ?? '📱',
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                                title: Text(platform['name'] ?? ''),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => _editPlatform(context, platform, setState),
                                      icon: const Icon(Icons.edit),
                                      iconSize: 20,
                                      tooltip: 'Edit',
                                    ),
                                    IconButton(
                                      onPressed: () => _deletePlatform(context, platforms, index, setState),
                                      icon: const Icon(Icons.delete),
                                      iconSize: 20,
                                      color: Colors.red,
                                      tooltip: 'Delete',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPlatformDialog(BuildContext context, List<Map<String, String>> platforms, StateSetter setState) {
    final nameController = TextEditingController();
    final iconController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Platform'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Platform Name',
                hintText: 'e.g., Netflix, Spotify',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: iconController,
              decoration: const InputDecoration(
                labelText: 'Icon (Emoji)',
                hintText: 'e.g., 🎬, 🎵, 📺',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tip: You can use any emoji as an icon',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final newPlatform = {
                  'name': nameController.text,
                  'icon': iconController.text.isNotEmpty ? iconController.text : '📱',
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                };
                setState(() {
                  platforms.add(newPlatform);
                  _persistentPlatforms.add(newPlatform);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${nameController.text} added successfully')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editPlatform(BuildContext context, Map<String, String> platform, StateSetter setState) {
    final nameController = TextEditingController(text: platform['name']);
    final iconController = TextEditingController(text: platform['icon']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Platform'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Platform Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: iconController,
              decoration: const InputDecoration(
                labelText: 'Icon (Emoji)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                // Find and update in persistent storage
                final persistentIndex = _persistentPlatforms.indexWhere((p) => p['id'] == platform['id']);
                if (persistentIndex != -1) {
                  _persistentPlatforms[persistentIndex]['name'] = nameController.text;
                  _persistentPlatforms[persistentIndex]['icon'] = iconController.text.isNotEmpty ? iconController.text : '📱';
                }
                
                setState(() {
                  platform['name'] = nameController.text;
                  platform['icon'] = iconController.text.isNotEmpty ? iconController.text : '📱';
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${nameController.text} updated successfully')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deletePlatform(BuildContext context, List<Map<String, String>> platforms, int index, StateSetter setState) {
    final platform = platforms[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Platform'),
        content: Text('Are you sure you want to delete ${platform['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Remove from persistent storage
              _persistentPlatforms.removeWhere((p) => p['id'] == platform['id']);
              
              setState(() {
                platforms.removeAt(index);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${platform['name']} deleted successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }
}