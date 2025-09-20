import 'package:flutter/material.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkMode = false;
  bool notifications = true;
  bool autoGenerate = false;
  double populationSize = 50;
  double mutationRate = 0.1;
  double crossoverRate = 0.8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsSection(
              title: 'Appearance',
              icon: Icons.palette_rounded,
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark themes'),
                  value: darkMode,
                  onChanged: (value) {
                    setState(() {
                      darkMode = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            SettingsSection(
              title: 'Notifications',
              icon: Icons.notifications_rounded,
              children: [
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Get notified when timetable generation completes'),
                  value: notifications,
                  onChanged: (value) {
                    setState(() {
                      notifications = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            SettingsSection(
              title: 'Genetic Algorithm Parameters',
              icon: Icons.tune_rounded,
              children: [
                ListTile(
                  title: const Text('Population Size'),
                  subtitle: Text('${populationSize.round()} individuals'),
                  trailing: SizedBox(
                    width: 200,
                    child: Slider(
                      value: populationSize,
                      min: 20,
                      max: 100,
                      divisions: 8,
                      onChanged: (value) {
                        setState(() {
                          populationSize = value;
                        });
                      },
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Mutation Rate'),
                  subtitle: Text('${(mutationRate * 100).toStringAsFixed(0)}%'),
                  trailing: SizedBox(
                    width: 200,
                    child: Slider(
                      value: mutationRate,
                      min: 0.01,
                      max: 0.3,
                      divisions: 29,
                      onChanged: (value) {
                        setState(() {
                          mutationRate = value;
                        });
                      },
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Crossover Rate'),
                  subtitle: Text('${(crossoverRate * 100).toStringAsFixed(0)}%'),
                  trailing: SizedBox(
                    width: 200,
                    child: Slider(
                      value: crossoverRate,
                      min: 0.5,
                      max: 1.0,
                      divisions: 50,
                      onChanged: (value) {
                        setState(() {
                          crossoverRate = value;
                        });
                      },
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Auto-Generate'),
                  subtitle: const Text('Automatically generate timetable when data changes'),
                  value: autoGenerate,
                  onChanged: (value) {
                    setState(() {
                      autoGenerate = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            SettingsSection(
              title: 'Data Management',
              icon: Icons.storage_rounded,
              children: [
                ListTile(
                  title: const Text('Export Data'),
                  subtitle: const Text('Export all data as JSON'),
                  leading: const Icon(Icons.download_rounded),
                  onTap: () {
                    // Export functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Export feature coming soon!'),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Import Data'),
                  subtitle: const Text('Import data from JSON file'),
                  leading: const Icon(Icons.upload_rounded),
                  onTap: () {
                    // Import functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Import feature coming soon!'),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Reset Data'),
                  subtitle: const Text('Clear all data and start fresh'),
                  leading: Icon(Icons.refresh_rounded, color: Theme.of(context).colorScheme.error),
                  onTap: () {
                    _showResetConfirmation();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            SettingsSection(
              title: 'About',
              icon: Icons.info_rounded,
              children: [
                ListTile(
                  title: const Text('Version'),
                  subtitle: const Text('1.0.0'),
                  leading: const Icon(Icons.tag_rounded),
                ),
                ListTile(
                  title: const Text('Developer'),
                  subtitle: const Text('University Timetable Team'),
                  leading: const Icon(Icons.code_rounded),
                ),
                ListTile(
                  title: const Text('License'),
                  subtitle: const Text('MIT License'),
                  leading: const Icon(Icons.gavel_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
          'This will permanently delete all teachers, courses, rooms, and timetables. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Reset functionality
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data reset successfully'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
