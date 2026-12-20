import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/bloc/hrms_bloc.dart';
import 'presentation/bloc/hrms_event.dart';
import 'presentation/bloc/hrms_state.dart';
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
    home: BlocBuilder<HrmsBloc, HrmsState>(
      builder: (context, state) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('REBS Workspace', style: TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              IconButton(
                tooltip: 'Sync now',
                onPressed: state.isSyncing ? null : () => context.read<HrmsBloc>().add(const SyncRequested()),
                icon: state.isSyncing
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
