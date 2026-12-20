import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models.dart';
import '../bloc/hrms_bloc.dart';
import '../bloc/hrms_event.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});
  @override Widget build(BuildContext context) {
    final c=context.watch<HrmsBloc>().state;
    final status=c.todayStatus;
    return ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Attendance actions',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),Text('GPS must be within 200 metres of ${c.employee.officeName}.'),
        const SizedBox(height:16),
        SizedBox(width:double.infinity,child:FilledButton.icon(
          onPressed:status==AttendanceStatus.notCheckedIn?()=>context.read<HrmsBloc>().add(const AttendanceActionRequested('check_in')):null,
          icon:const Icon(Icons.login),label:const Text('Check in'))),
        const SizedBox(height:8),
        SizedBox(width:double.infinity,child:OutlinedButton.icon(
          onPressed:status==AttendanceStatus.checkedIn?()=>context.read<HrmsBloc>().add(const AttendanceActionRequested('check_out')):null,
          icon:const Icon(Icons.logout),label:const Text('Check out'))),
        if(c.message!=null) Padding(padding:const EdgeInsets.only(top:12),child:Text(c.message!,style:TextStyle(color:Theme.of(context).colorScheme.primary))),
      ]))),
      const SizedBox(height:12),
      const Text('Local events',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      if(c.events.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('No attendance events yet.'))),
      ...c.events.reversed.map((e)=>Card(child:ListTile(
        leading:Icon(e.type=='check_in'?Icons.login:Icons.logout),
        title:Text(e.type=='check_in'?'Check in':'Check out'),
        subtitle:Text('${e.timestamp.toLocal()} • ${e.latitude.toStringAsFixed(4)}, ${e.longitude.toStringAsFixed(4)}'),
        trailing:Text(switch(e.syncStatus){SyncStatus.pending=>'Pending Sync',SyncStatus.synced=>'Synced',SyncStatus.rejected=>'Rejected'},style:const TextStyle(fontSize:11)),
      ))),
      const SizedBox(height:8),
      const Text('Reviewer location simulation',style:TextStyle(fontWeight:FontWeight.bold)),
      const Text('For repeatable testing, run with --dart-define=SIMULATE_LOCATION=true and use the documented coordinates in README. Production builds should disable simulation.'),
    ]);
  }
}
