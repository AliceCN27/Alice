import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'screens/tasks_screen.dart';
import 'screens/week_screen.dart';
import 'screens/month_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider(),
      child: const TaskNavigatorApp(),
    ),
  );
}

class TaskNavigatorApp extends StatelessWidget {
  const TaskNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<TaskProvider>().darkMode;

    return MaterialApp(
      title: 'Tarefas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _screens = [
    TasksScreen(),
    WeekScreen(),
    MonthScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final dark = provider.darkMode;
    final activeTab = provider.activeTab;

    // Background gradient
    final bgStart = dark ? const Color(0xFF0D0D14) : const Color(0xFFF2F2F7);
    final bgEnd = dark ? const Color(0xFF14141E) : const Color(0xFFE8E8F0);

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: dark ? const Color(0xFF0D0D14) : const Color(0xFFF2F2F7),
    ));

    return Scaffold(
      backgroundColor: bgStart,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgStart, bgEnd],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: _screens[activeTab],
        ),
      ),
      bottomNavigationBar: _BottomTabBar(
        activeTab: activeTab,
        dark: dark,
        onTabSelected: provider.setActiveTab,
      ),
    );
  }
}

class _BottomTabBar extends StatelessWidget {
  final int activeTab;
  final bool dark;
  final ValueChanged<int> onTabSelected;

  const _BottomTabBar({
    required this.activeTab,
    required this.dark,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = dark ? const Color(0xFF0D0D14) : const Color(0xFFF2F2F7);
    final brd = dark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: brd)),
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 56 + (bottomPadding > 0 ? 0 : 8),
          padding: EdgeInsets.only(bottom: bottomPadding > 0 ? 0 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TabItem(
                icon: _buildTasksIcon(activeTab == 0),
                label: 'Tarefas',
                active: activeTab == 0,
                dark: dark,
                onTap: () => onTabSelected(0),
              ),
              _TabItem(
                icon: _buildWeekIcon(activeTab == 1),
                label: 'Semana',
                active: activeTab == 1,
                dark: dark,
                onTap: () => onTabSelected(1),
              ),
              _TabItem(
                icon: _buildMonthIcon(activeTab == 2),
                label: 'Mês',
                active: activeTab == 2,
                dark: dark,
                onTap: () => onTabSelected(2),
              ),
              _TabItem(
                icon: _buildSettingsIcon(activeTab == 3),
                label: 'Config',
                active: activeTab == 3,
                dark: dark,
                onTap: () => onTabSelected(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasksIcon(bool active) {
    final c = active ? const Color(0xFF0A84FF) : Colors.grey;
    return Icon(active ? Icons.checklist_rounded : Icons.checklist_outlined, color: c, size: 24);
  }

  Widget _buildWeekIcon(bool active) {
    final c = active ? const Color(0xFF0A84FF) : Colors.grey;
    return Icon(active ? Icons.calendar_view_week_rounded : Icons.calendar_view_week_outlined, color: c, size: 24);
  }

  Widget _buildMonthIcon(bool active) {
    final c = active ? const Color(0xFF0A84FF) : Colors.grey;
    return Icon(active ? Icons.calendar_month_rounded : Icons.calendar_month_outlined, color: c, size: 24);
  }

  Widget _buildSettingsIcon(bool active) {
    final c = active ? const Color(0xFF0A84FF) : Colors.grey;
    return Icon(active ? Icons.settings_rounded : Icons.settings_outlined, color: c, size: 24);
  }
}

class _TabItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool active;
  final bool dark;
  final VoidCallback onTap;

  const _TabItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.dark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFF0A84FF);
    final inactiveColor = dark ? Colors.white.withValues(alpha: 0.36) : Colors.black.withValues(alpha: 0.34);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
