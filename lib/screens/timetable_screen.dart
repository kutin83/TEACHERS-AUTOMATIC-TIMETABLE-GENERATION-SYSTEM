import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../widgets/timetable_view.dart';
import '../services/export_service.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  String? selectedTeacherId;
  String? selectedRoomId;
  bool showConflictsOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Timetable'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(
              showConflictsOnly ? Icons.visibility : Icons.visibility_off,
              color: showConflictsOnly ? Theme.of(context).colorScheme.error : null,
            ),
            onPressed: () {
              setState(() {
                showConflictsOnly = !showConflictsOnly;
              });
            },
            tooltip: showConflictsOnly ? 'Show all' : 'Show conflicts only',
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: () {
              // Export timetable
              _showExportDialog();
            },
            tooltip: 'Export timetable',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.currentTimetable == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    size: 128,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Timetable Generated',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Generate a timetable from the Dashboard to view it here',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: appState.isGenerating
                        ? null
                        : () => appState.generateTimetable(),
                    icon: appState.isGenerating
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      appState.isGenerating ? 'Generating...' : 'Generate Timetable',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Filters
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Teacher filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedTeacherId,
                        decoration: const InputDecoration(
                          labelText: 'Filter by Teacher',
                          prefixIcon: Icon(Icons.person_rounded),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Teachers'),
                          ),
                          ...appState.teachers.map((teacher) => DropdownMenuItem(
                                value: teacher.id,
                                child: Text(teacher.name),
                              )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedTeacherId = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Room filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedRoomId,
                        decoration: const InputDecoration(
                          labelText: 'Filter by Room',
                          prefixIcon: Icon(Icons.meeting_room_rounded),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All Rooms'),
                          ),
                          ...appState.rooms.map((room) => DropdownMenuItem(
                                value: room.id,
                                child: Text(room.name),
                              )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedRoomId = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Clear filters
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectedTeacherId = null;
                          selectedRoomId = null;
                        });
                      },
                      icon: const Icon(Icons.clear_rounded),
                      tooltip: 'Clear filters',
                    ),
                  ],
                ),
              ),
              
              // Timetable
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TimetableView(
                    timetable: appState.currentTimetable!,
                    selectedTeacherId: selectedTeacherId,
                    selectedRoomId: selectedRoomId,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Timetable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose export format:'),
            const SizedBox(height: 16),
            Consumer<AppState>(
              builder: (context, appState, child) {
                if (appState.currentTimetable == null) {
                  return const Text('No timetable to export');
                }
                
                return Column(
                  children: [
                    _buildExportOption(
                      context,
                      title: 'PDF Document',
                      subtitle: 'Export as a printable PDF document',
                      icon: Icons.picture_as_pdf_rounded,
                      color: Colors.red,
                      onTap: () {
                        Navigator.of(context).pop();
                        _exportAsPdf(appState);
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildExportOption(
                      context,
                      title: 'Excel Spreadsheet',
                      subtitle: 'Export as an Excel spreadsheet',
                      icon: Icons.table_chart_rounded,
                      color: Colors.green,
                      onTap: () {
                        Navigator.of(context).pop();
                        _exportAsExcel(appState);
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildExportOption(
                      context,
                      title: 'CSV File',
                      subtitle: 'Export as a CSV file',
                      icon: Icons.insert_drive_file_rounded,
                      color: Colors.blue,
                      onTap: () {
                        Navigator.of(context).pop();
                        _exportAsCsv(appState);
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  void _exportAsPdf(AppState appState) async {
    final exportService = ExportService();
    
    try {
      final result = await exportService.exportToPdf(
        timetable: appState.currentTimetable!,
        teachers: appState.teachers,
        courses: appState.courses,
        rooms: appState.rooms,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF exported successfully: $result'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _exportAsExcel(AppState appState) async {
    final exportService = ExportService();
    
    try {
      final result = await exportService.exportToExcel(
        timetable: appState.currentTimetable!,
        teachers: appState.teachers,
        courses: appState.courses,
        rooms: appState.rooms,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Excel exported successfully: $result'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export Excel: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _exportAsCsv(AppState appState) async {
    final exportService = ExportService();
    
    try {
      final result = await exportService.exportToCsv(
        timetable: appState.currentTimetable!,
        teachers: appState.teachers,
        courses: appState.courses,
        rooms: appState.rooms,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CSV exported successfully: $result'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export CSV: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
