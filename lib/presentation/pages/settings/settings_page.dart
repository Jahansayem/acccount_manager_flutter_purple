import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:account_manager/presentation/providers/platform_provider.dart';
import 'package:account_manager/core/services/duration_service.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

/// Settings page for app configuration and user preferences
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {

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
  void _showDurationOptions(BuildContext context) async {
    final currentDurations = await DurationService.getDurations();
    List<int> tempDurations = List.from(currentDurations);
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Duration Options'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Manage subscription durations')),
                    IconButton(
                      onPressed: () => _showAddDurationDialog(context, tempDurations, setState),
                      icon: const Icon(Icons.add),
                      tooltip: 'Add Duration',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.green.withOpacity(0.1),
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: tempDurations.isEmpty
                      ? const Center(
                          child: Text('No durations available'),
                        )
                      : ListView.builder(
                          itemCount: tempDurations.length,
                          itemBuilder: (context, index) {
                            final duration = tempDurations[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.deepPurple.withOpacity(0.1),
                                  child: Text(
                                    '$duration',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                title: Text('$duration days'),
                                trailing: tempDurations.length > 1
                                    ? IconButton(
                                        onPressed: () {
                                          setState(() {
                                            tempDurations.removeAt(index);
                                          });
                                        },
                                        icon: const Icon(Icons.delete),
                                        color: Colors.red,
                                        tooltip: 'Delete',
                                      )
                                    : const Icon(Icons.lock_outline, color: Colors.grey),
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
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await DurationService.saveDurations(tempDurations);
                Navigator.of(context).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Duration options saved successfully!')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showAddDurationDialog(BuildContext context, List<int> durations, StateSetter setState) {
    final durationController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: durationController,
              decoration: const InputDecoration(
                labelText: 'Duration (days)',
                hintText: 'e.g., 180, 365',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            const Text(
              'Add custom subscription duration in days',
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
              final durationText = durationController.text.trim();
              if (durationText.isNotEmpty) {
                final duration = int.tryParse(durationText);
                if (duration != null && duration > 0 && !durations.contains(duration)) {
                  setState(() {
                    durations.add(duration);
                    durations.sort();
                  });
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$duration days added successfully')),
                  );
                } else if (durations.contains(duration)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$duration days already exists')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: Colors.deepPurple,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Account Manager'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'A comprehensive Flutter-based business management solution for:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text('• Subscription account management'),
            const Text('• Customer tracking with smart notes'),
            const Text('• Financial reporting & analytics'),
            const Text('• Real-time cloud synchronization'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🏗️ Built with Modern Technology',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Flutter 3.1+ • Dart • Supabase\nRiverpod • Hive • Clean Architecture',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '© 2024 • Built for professional business management',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPlatformManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
                    onPressed: () => _showAddPlatformDialog(context),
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
                child: Consumer(
                  builder: (context, ref, child) {
                    final platformsAsync = ref.watch(platformNotifierProvider);
                    
                    return platformsAsync.when(
                      data: (platforms) {
                        if (platforms.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.apps, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('No platforms yet'),
                                Text('Add your first platform to get started'),
                              ],
                            ),
                          );
                        }
                        
                        return ListView.builder(
                          itemCount: platforms.length,
                          itemBuilder: (context, index) {
                            final platform = platforms[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.deepPurple.withOpacity(0.1),
                                  child: Text(
                                    platform.iconValue ?? '📱',
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                                title: Text(platform.name),
                                subtitle: platform.description != null 
                                    ? Text(platform.description!, style: const TextStyle(fontSize: 12))
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => _editPlatform(context, platform),
                                      icon: const Icon(Icons.edit),
                                      iconSize: 20,
                                      tooltip: 'Edit',
                                    ),
                                    IconButton(
                                      onPressed: () => _deletePlatformConfirm(context, platform),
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
                        );
                      },
                      loading: () => const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading platforms...'),
                          ],
                        ),
                      ),
                      error: (error, _) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text('Error loading platforms: $error'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => ref.refresh(platformNotifierProvider),
                              child: const Text('Retry'),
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
    );
  }

  void _showAddPlatformDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final iconController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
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
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'e.g., Streaming service',
                  border: OutlineInputBorder(),
                ),
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: iconController,
                decoration: const InputDecoration(
                  labelText: 'Icon (Emoji)',
                  hintText: 'e.g., 🎬, 🎵, 📺',
                  border: OutlineInputBorder(),
                ),
                enabled: !isLoading,
              ),
              const SizedBox(height: 8),
              const Text(
                'Tip: You can use any emoji as an icon',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (isLoading) ...[
                const SizedBox(height: 16),
                const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('Adding platform and syncing to cloud...'),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isLoading ? null : () async {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() => isLoading = true);
                  
                  try {
                    final platformNotifier = ref.read(platformNotifierProvider.notifier);
                    final success = await platformNotifier.addPlatform(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim().isEmpty 
                          ? null 
                          : descriptionController.text.trim(),
                      iconValue: iconController.text.trim().isEmpty 
                          ? '📱' 
                          : iconController.text.trim(),
                      colorHex: '#6A5ACD',
                    );
                    
                    if (success && mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${nameController.text.trim()} added and synced successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else if (mounted) {
                      setState(() => isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to add platform'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() => isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _editPlatform(BuildContext context, PlatformEntity platform) {
    final nameController = TextEditingController(text: platform.name);
    final descriptionController = TextEditingController(text: platform.description ?? '');
    final iconController = TextEditingController(text: platform.iconValue ?? '');
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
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
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: iconController,
                decoration: const InputDecoration(
                  labelText: 'Icon (Emoji)',
                  border: OutlineInputBorder(),
                ),
                enabled: !isLoading,
              ),
              if (isLoading) ...[
                const SizedBox(height: 16),
                const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('Updating platform and syncing to cloud...'),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isLoading ? null : () async {
                if (nameController.text.trim().isNotEmpty) {
                  setState(() => isLoading = true);
                  
                  try {
                    final updatedPlatform = platform.copyWith(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim().isEmpty 
                          ? null 
                          : descriptionController.text.trim(),
                      iconValue: iconController.text.trim().isEmpty 
                          ? '📱' 
                          : iconController.text.trim(),
                      updatedAt: DateTime.now(),
                    );
                    
                    final platformNotifier = ref.read(platformNotifierProvider.notifier);
                    final success = await platformNotifier.updatePlatform(updatedPlatform);
                    
                    if (success && mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${nameController.text.trim()} updated and synced successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else if (mounted) {
                      setState(() => isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to update platform'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() => isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePlatformConfirm(BuildContext context, PlatformEntity platform) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Platform'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to delete ${platform.name}?'),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone and will sync to the cloud immediately.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Close the confirmation dialog first
              Navigator.of(context).pop();
              
              // Store the context for the loading dialog
              BuildContext? loadingContext;
              
              // Show loading indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) {
                  loadingContext = dialogContext;
                  return const AlertDialog(
                    content: Row(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(width: 16),
                        Text('Deleting platform and syncing to cloud...'),
                      ],
                    ),
                  );
                },
              );
              
              try {
                final platformNotifier = ref.read(platformNotifierProvider.notifier);
                
                // Add timeout protection for the deletion operation
                final success = await Future.any([
                  platformNotifier.deletePlatform(platform.id),
                  Future.delayed(const Duration(seconds: 30), () => false),
                ]);
                
                // Close loading dialog using stored context
                if (loadingContext != null && mounted) {
                  Navigator.of(loadingContext!).pop();
                }
                
                if (mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${platform.name} deleted and synced successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete platform or operation timed out'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } catch (e) {
                // Ensure loading dialog is closed even on exception
                if (loadingContext != null && mounted) {
                  try {
                    Navigator.of(loadingContext!).pop();
                  } catch (popError) {
                    print('⚠️ Error closing loading dialog: $popError');
                  }
                }
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting platform: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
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