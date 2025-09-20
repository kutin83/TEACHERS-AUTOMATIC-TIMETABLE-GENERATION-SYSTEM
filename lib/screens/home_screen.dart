import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'admin/admin_dashboard_screen.dart';
import 'teacher/teacher_timetable_screen.dart';
import 'student/student_timetable_screen.dart';
import 'settings_screen.dart';
import 'timetable_screen.dart';
import 'teachers_screen.dart';
import 'courses_screen.dart';
import 'rooms_screen.dart';
import 'student_view_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final user = authService.currentUser!;
        
        // Different navigation based on user role
        switch (user.role) {
          case UserRole.admin:
            return _buildAdminInterface(user);
          case UserRole.teacher:
            return _buildTeacherInterface(user);
          case UserRole.student:
            return _buildStudentInterface(user);
        }
      },
    );
  }

  Widget _buildAdminInterface(User user) {
    final List<Widget> _screens = [
      const AdminDashboardScreen(),
      const TimetableScreen(),
      const TeachersScreen(),
      const CoursesScreen(),
      const RoomsScreen(),
      const StudentViewScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          // Admin Sidebar
          Container(
            width: 280,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSidebarHeader(user),
                const Divider(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildNavItem(
                        icon: Icons.dashboard_rounded,
                        title: 'Dashboard',
                        index: 0,
                      ),
                      _buildNavItem(
                        icon: Icons.calendar_view_week,
                        title: 'Timetable',
                        index: 1,
                      ),
                      _buildNavItem(
                        icon: Icons.people_rounded,
                        title: 'Teachers',
                        index: 2,
                      ),
                      _buildNavItem(
                        icon: Icons.book_rounded,
                        title: 'Courses',
                        index: 3,
                      ),
                      _buildNavItem(
                        icon: Icons.meeting_room_rounded,
                        title: 'Rooms',
                        index: 4,
                      ),
                      _buildNavItem(
                        icon: Icons.school_rounded,
                        title: 'Student View',
                        index: 5,
                      ),
                      _buildNavItem(
                        icon: Icons.settings_rounded,
                        title: 'Settings',
                        index: 6,
                      ),
                    ],
                  ),
                ),
                _buildGenerateButton(),
                _buildSignOutButton(),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherInterface(User user) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Teacher Portal - ${user.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: () {
              // Show notifications
            },
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.person_rounded),
                  title: const Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to profile
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign Out'),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<AuthService>(context, listen: false).signOut();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: const TeacherTimetableScreen(),
    );
  }

  Widget _buildStudentInterface(User user) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Student Portal - ${user.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_rounded),
            onPressed: () {
              // Show notifications
            },
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.person_rounded),
                  title: const Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to profile
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign Out'),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<AuthService>(context, listen: false).signOut();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      body: const StudentTimetableScreen(),
    );
  }

  Widget _buildSidebarHeader(User user) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.schedule,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'University\nTimetable',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              user.role.toString().split('.').last.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildGenerateButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Consumer<AppState>(
        builder: (context, appState, child) {
          final requirements = appState.getGenerationRequirements();
          final canGenerate = appState.canGenerateTimetable();
          
          return Column(
            children: [
              if (!canGenerate) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Requirements Missing:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...requirements['missingRequirements'].map<Widget>((req) => 
                        Text(
                          '• $req',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onErrorContainer,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (appState.isGenerating || !canGenerate)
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
                    appState.isGenerating 
                        ? 'Generating...' 
                        : canGenerate 
                            ? 'Generate' 
                            : 'Add Data First',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canGenerate 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceVariant,
                    foregroundColor: canGenerate 
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSignOutButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {
            Provider.of<AuthService>(context, listen: false).signOut();
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign Out'),
        ),
      ),
    );
  }
}