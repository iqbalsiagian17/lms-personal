import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class LecturerShell extends ConsumerStatefulWidget {
  const LecturerShell({super.key});

  @override
  ConsumerState<LecturerShell> createState() => _LecturerShellState();
}

class _LecturerShellState extends ConsumerState<LecturerShell> {
  int _currentIndex = 0;

  static const _pages = [
    AppEmptyState(
      icon: Icons.dashboard_outlined,
      title: 'Lecturer Dashboard',
      subtitle: 'Overview of your assigned classes and pending grading.',
    ),
    AppEmptyState(
      icon: Icons.menu_book_outlined,
      title: 'Courses',
      subtitle: 'Manage course materials, modules, and assignments.',
    ),
    AppEmptyState(
      icon: Icons.grading_outlined,
      title: 'Grading',
      subtitle: 'Review and grade student submissions.',
    ),
    AppEmptyState(
      icon: Icons.fact_check_outlined,
      title: 'Attendance',
      subtitle: 'Manage class attendance.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LMS — Lecturer'),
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
          NavigationDestination(icon: Icon(Icons.grading_outlined), label: 'Grading'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), label: 'Attendance'),
        ],
      ),
    );
  }
}
