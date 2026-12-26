import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class StudentShell extends ConsumerStatefulWidget {
  const StudentShell({super.key});

  @override
  ConsumerState<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends ConsumerState<StudentShell> {
  int _currentIndex = 0;

  static const _pages = [
    AppEmptyState(
      icon: Icons.dashboard_outlined,
      title: 'Student Dashboard',
      subtitle: 'Overview of your schedule, upcoming tasks, and progress.',
    ),
    AppEmptyState(
      icon: Icons.menu_book_outlined,
      title: 'Courses',
      subtitle: 'Browse your enrolled courses.',
    ),
    AppEmptyState(
      icon: Icons.assignment_outlined,
      title: 'Assignments',
      subtitle: 'View and submit your assignments.',
    ),
    AppEmptyState(
      icon: Icons.quiz_outlined,
      title: 'Quizzes',
      subtitle: 'Take course quizzes.',
    ),
    AppEmptyState(
      icon: Icons.bar_chart_outlined,
      title: 'Grades',
      subtitle: 'View your grades and academic transcript.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LMS — Student'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.quiz_outlined), label: 'Quizzes'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Grades'),
        ],
      ),
    );
  }
}
