import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/hrms_controller.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/attendance_screen.dart';
import 'presentation/screens/leave_screen.dart';

class RebsApp extends StatelessWidget {
  const RebsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'REBS Employee Workspace',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2457A6)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      cardTheme: CardThemeData(elevation: 0, color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    ),
    home: Consumer<HrmsController>(
      builder: (context, c, _) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('REBS Workspace', style: TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              IconButton(
                tooltip: 'Sync now',
                onPressed: c.isSyncing ? null : c.syncNow,
                icon: c.isSyncing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.sync),
              ),
            ],
            bottom: const TabBar(tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Home'),
              Tab(icon: Icon(Icons.fingerprint), text: 'Attendance'),
              Tab(icon: Icon(Icons.event_note), text: 'Leave'),
            ]),
          ),
          body: const TabBarView(children: [
            DashboardScreen(), AttendanceScreen(), LeaveScreen(),
          ]),
        ),
      ),
    ),
  );
}
