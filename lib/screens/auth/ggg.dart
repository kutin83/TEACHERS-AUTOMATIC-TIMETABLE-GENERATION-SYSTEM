// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../models/app_state.dart';
// import '../widgets/stats_card.dart';
// import '../widgets/recent_changes_list.dart';
// import '../widgets/conflict_summary.dart';
// import '../widgets/timetable_view.dart';
// import 'timetable_screen.dart';
// import 'teachers_screen.dart';
// import 'courses_screen.dart';
// import 'rooms_screen.dart';
// import 'student_view_screen.dart';
// import 'settings_screen.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _selectedIndex = 0;

//   final List<Widget> _screens = [
//     const DashboardScreen(),
//     const TimetableScreen(),
//     const TeachersScreen(),
//     const CoursesScreen(),
//     const RoomsScreen(),
//     const StudentViewScreen(),
//     const SettingsScreen(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Row(
//         children: [
//           // Sidebar Navigation
//           Container(
//             width: 280,
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.surface,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 10,
//                   offset: const Offset(2, 0),
//                 ),
//               ],
//             ),
//             child: Column(
//               children: [
//                 // Logo and Title
//                 Container(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     children: [
//                       Container(
//                         width: 60,
//                         height: 60,
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               Theme.of(context).colorScheme.primary,
//                               Theme.of(context).colorScheme.secondary,
//                             ],
//                           ),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: const Icon(
//                           Icons.schedule,
//                           color: Colors.white,
//                           size: 30,
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Text(
//                         'University\nTimetable',
//                         textAlign: TextAlign.center,
//                         style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                               height: 1.2,
//                             ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Divider(),
//                 // Navigation Items
//                 Expanded(
//                   child: ListView(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     children: [
//                       _buildNavItem(
//                         icon: Icons.dashboard_rounded,
//                         title: 'Dashboard',
//                         index: 0,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.calendar_view_week,
//                         title: 'Timetable',
//                         index: 1,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.people_rounded,
//                         title: 'Teachers',
//                         index: 2,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.book_rounded,
//                         title: 'Courses',
//                         index: 3,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.meeting_room_rounded,
//                         title: 'Rooms',
//                         index: 4,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.school_rounded,
//                         title: 'Student View',
//                         index: 5,
//                       ),
//                       _buildNavItem(
//                         icon: Icons.settings_rounded,
//                         title: 'Settings',
//                         index: 6,
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Generate Button
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   child: Consumer<AppState>(
//                     builder: (context, appState, child) {
//                       final requirements = appState.getGenerationRequirements();
//                       final canGenerate = appState.canGenerateTimetable();
                      
//                       return Column(
//                         children: [
//                           if (!canGenerate) ...[
//                             Container(
//                               padding: const EdgeInsets.all(12),
//                               margin: const EdgeInsets.only(bottom: 12),
//                               decoration: BoxDecoration(
//                                 color: Theme.of(context).colorScheme.errorContainer,
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Requirements Missing:',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       color: Theme.of(context).colorScheme.onErrorContainer,
//                                       fontSize: 12,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   ...requirements['missingRequirements'].map<Widget>((req) => 
//                                     Text(
//                                       '• $req',
//                                       style: TextStyle(
//                                         color: Theme.of(context).colorScheme.onErrorContainer,
//                                         fontSize: 11,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                           SizedBox(
//                             width: double.infinity,
//                             height: 48,
//                             child: ElevatedButton.icon(
//                               onPressed: (appState.isGenerating || !canGenerate)
//                                   ? null
//                                   : () => appState.generateTimetable(),
//                               icon: appState.isGenerating
//                                   ? SizedBox(
//                                       width: 16,
//                                       height: 16,
//                                       child: CircularProgressIndicator(
//                                         strokeWidth: 2,
//                                         color: Theme.of(context).colorScheme.onPrimary,
//                                       ),
//                                     )
//                                   : const Icon(Icons.auto_awesome),
//                               label: Text(
//                                 appState.isGenerating 
//                                     ? 'Generating...' 
//                                     : canGenerate 
//                                         ? 'Generate' 
//                                         : 'Add Data First',
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: canGenerate 
//                                     ? Theme.of(context).colorScheme.primary
//                                     : Theme.of(context).colorScheme.surfaceVariant,
//                                 foregroundColor: canGenerate 
//                                     ? Colors.white
//                                     : Theme.of(context).colorScheme.onSurfaceVariant,
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Main Content
//           Expanded(
//             child: _screens[_selectedIndex],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNavItem({
//     required IconData icon,
//     required String title,
//     required int index,
//   }) {
//     final isSelected = _selectedIndex == index;
    
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: ListTile(
//         leading: Icon(
//           icon,
//           color: isSelected
//               ? Theme.of(context).colorScheme.primary
//               : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
//         ),
//         title: Text(
//           title,
//           style: TextStyle(
//             color: isSelected
//                 ? Theme.of(context).colorScheme.primary
//                 : Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
//             fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           ),
//         ),
//         selected: isSelected,
//         selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         onTap: () {
//           setState(() {
//             _selectedIndex = index;
//           });
//         },
//       ),
//     );
//   }
// }

// class DashboardScreen extends StatelessWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Theme.of(context).colorScheme.background,
//       appBar: AppBar(
//         title: const Text('Dashboard'),
//         automaticallyImplyLeading: false,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: () {
//               // Refresh dashboard
//             },
//           ),
//           const SizedBox(width: 16),
//         ],
//       ),
//       body: Consumer<AppState>(
//         builder: (context, appState, child) {
//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Welcome Section
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         Theme.of(context).colorScheme.primary,
//                         Theme.of(context).colorScheme.secondary,
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Welcome to University Timetable Generator',
//                         style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                             ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Optimize your university schedule using advanced genetic algorithms',
//                         style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                               color: Colors.white.withOpacity(0.9),
//                             ),
//                       ),
//                       if (appState.isGenerating) ...[
//                         const SizedBox(height: 16),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Generation ${appState.currentGeneration} • Fitness: ${appState.bestFitness.toStringAsFixed(1)}',
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             LinearProgressIndicator(
//                               value: appState.generationProgress,
//                               backgroundColor: Colors.white.withOpacity(0.3),
//                               valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
                
//                 // Stats Row
//                 Row(
//                   children: [
//                     Expanded(
//                       child: StatsCard(
//                         title: 'Teachers',
//                         value: appState.teachers.length.toString(),
//                         icon: Icons.people_rounded,
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: StatsCard(
//                         title: 'Courses',
//                         value: appState.courses.length.toString(),
//                         icon: Icons.book_rounded,
//                         color: Theme.of(context).colorScheme.secondary,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: StatsCard(
//                         title: 'Rooms',
//                         value: appState.rooms.length.toString(),
//                         icon: Icons.meeting_room_rounded,
//                         color: Theme.of(context).colorScheme.tertiary,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: StatsCard(
//                         title: 'Conflicts',
//                         value: appState.totalConflicts.toString(),
//                         icon: Icons.warning_rounded,
//                         color: appState.totalConflicts > 0 
//                             ? Theme.of(context).colorScheme.error 
//                             : Colors.green,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
                
//                 // Content Row
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Timetable Preview
//                     Expanded(
//                       flex: 2,
//                       child: Card(
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     'Timetable Preview',
//                                     style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                   ),
//                                   if (appState.currentTimetable != null)
//                                     Chip(
//                                       label: Text(
//                                         'Fitness: ${appState.bestFitness.toStringAsFixed(1)}',
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                       backgroundColor: appState.bestFitness >= 90
//                                           ? Colors.green.withOpacity(0.2)
//                                           : appState.bestFitness >= 70
//                                               ? Colors.orange.withOpacity(0.2)
//                                               : Colors.red.withOpacity(0.2),
//                                     ),
//                                 ],
//                               ),
//                               const SizedBox(height: 16),
//                               SizedBox(
//                                 height: 400,
//                                 child: appState.currentTimetable != null
//                                     ? TimetableView(timetable: appState.currentTimetable!)
//                                     : Center(
//                                         child: Column(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           children: [
//                                             Icon(
//                                               Icons.calendar_month_rounded,
//                                               size: 64,
//                                               color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
//                                             ),
//                                             const SizedBox(height: 16),
//                                             Text(
//                                               'No timetable generated yet',
//                                               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                                                     color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
//                                                   ),
//                                             ),
//                                             const SizedBox(height: 8),
//                                             Text(
//                                               'Click "Generate" to create an optimized schedule',
//                                               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                                     color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
//                                                   ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
                    
//                     // Sidebar
//                     Expanded(
//                       child: Column(
//                         children: [
//                           // Conflicts
//                           ConflictSummary(),
//                           const SizedBox(height: 16),
                          
//                           // Recent Changes
//                           RecentChangesList(),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
