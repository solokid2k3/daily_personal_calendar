import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_sidebar.dart';
import 'features/calendar/presentation/screens/calendar_screen.dart';
import 'features/tasks/presentation/screens/task_board_screen.dart';
import 'features/analytics/presentation/screens/analytics_dashboard_screen.dart';
import 'features/notifications/presentation/notification_settings_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';

/// Root app widget with sidebar navigation and page switching.
class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Personal Calendar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _screens = <Widget>[
    CalendarScreen(),
    TaskBoardScreen(),
    AnalyticsDashboardScreen(),
    NotificationSettingsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: (index) => setState(() => _selectedIndex = index),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(
                key: ValueKey(_selectedIndex),
                child: _screens[_selectedIndex],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
