import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/models.dart';
import '../bloc/hrms_bloc.dart';
import '../bloc/hrms_event.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override Widget build(BuildContext context) {
    final c=context.watch<HrmsBloc>().state;
    final status=switch(c.todayStatus){AttendanceStatus.notCheckedIn=>'Not Checked In',AttendanceStatus.checkedIn=>'Checked In',AttendanceStatus.checkedOut=>'Checked Out'};
    return RefreshIndicator(onRefresh:() async {
      final bloc=context.read<HrmsBloc>();
      bloc.add(const DashboardRefreshRequested());
      await bloc.stream.firstWhere((state) => !state.isLoading);
    },child:ListView(padding:const EdgeInsets.all(16),children:[
      if(c.isOffline) const _Banner(text:'Offline mode — showing saved information',icon:Icons.cloud_off),
      if(c.error!=null) _Banner(text:c.error!,icon:Icons.info_outline),
      if(c.isLoading) const LinearProgressIndicator(),
      Text('Good day, ${c.employee.name}',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:4), Text('${c.employee.id} • ${c.employee.department}',style:TextStyle(color:Colors.grey[700])),
      const SizedBox(height:16),
      _Panel(title:"Today's attendance",child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(status,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),
        Text('Check-in: ${c.todayCheckIn == null ? '—' : DateFormat('hh:mm a').format(c.todayCheckIn!.toLocal())}'),
        Text('Check-out: ${c.todayCheckOut == null ? '—' : DateFormat('hh:mm a').format(c.todayCheckOut!.toLocal())}'),
        Text('Elapsed: ${_duration(c.todayCheckIn, c.todayCheckOut)}'),
        const SizedBox(height:4),
        Text('Office: ${c.employee.officeName}'),
        Row(children:[
          Icon(c.pendingCount > 0 ? Icons.cloud_upload_outlined : Icons.cloud_done_outlined, size:16,
            color:c.pendingCount > 0 ? Colors.orange : Colors.green),
          const SizedBox(width:6),
          Text(c.pendingCount > 0 ? '${c.pendingCount} attendance event(s) pending sync' : 'Attendance events synced'),
        ]),
      ])),
      const SizedBox(height:12),
      Row(children:[
        Expanded(child:_Metric(title:'Available leave',value:'${c.balance} days',icon:Icons.beach_access)),
        const SizedBox(width:12), Expanded(child:_Metric(title:'Sync queue',value:'${c.pendingCount} pending',icon:Icons.sync)),
      ]),
      const SizedBox(height:18), Text('Latest attendance',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),
      if(c.records.isEmpty) const _Panel(child:Text('No attendance records available yet.')),
      ...c.records.take(5).map((r)=>_Panel(child:Row(children:[
        const Icon(Icons.calendar_today_outlined),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(DateFormat('EEE, dd MMM yyyy').format(r.date),style:const TextStyle(fontWeight:FontWeight.w600)),
          Text('In: ${r.checkIn==null?'—':DateFormat('hh:mm a').format(r.checkIn!)}   Out: ${r.checkOut==null?'—':DateFormat('hh:mm a').format(r.checkOut!)}'),
        ]))
      ]))),
    ]));
  }
}
String _duration(DateTime? checkIn, DateTime? checkOut) {
  if (checkIn == null) return '—';
  final end = checkOut ?? DateTime.now();
  final elapsed = end.difference(checkIn);
  if (elapsed.isNegative) return '—';
  final hours = elapsed.inHours;
  final minutes = elapsed.inMinutes.remainder(60);
  return '${hours}h ${minutes}m${checkOut == null ? ' (running)' : ''}';
}

class _Banner extends StatelessWidget { final String text; final IconData icon; const _Banner({required this.text,required this.icon});
  @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.amber.shade100,borderRadius:BorderRadius.circular(12)),child:Row(children:[Icon(icon),const SizedBox(width:8),Expanded(child:Text(text))]));}
class _Panel extends StatelessWidget { final String? title; final Widget child; const _Panel({this.title,required this.child});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[if(title!=null)Padding(padding:const EdgeInsets.only(bottom:8),child:Text(title!,style:const TextStyle(fontWeight:FontWeight.bold))),child])));}
class _Metric extends StatelessWidget { final String title,value; final IconData icon; const _Metric({required this.title,required this.value,required this.icon});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(height:10),Text(value,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text(title,style:TextStyle(color:Colors.grey[700]))])));}
