import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../domain/models.dart';
import '../hrms_controller.dart';

class LeaveScreen extends StatefulWidget { const LeaveScreen({super.key}); @override State<LeaveScreen> createState()=>_LeaveScreenState(); }
class _LeaveScreenState extends State<LeaveScreen> {
  String type='Casual'; DateTime? start,end; final reason=TextEditingController(); bool submitting=false;
  @override void dispose(){reason.dispose();super.dispose();}
  Future<void> pick(bool isStart) async {
    final now=DateTime.now(); final d=await showDatePicker(context:context,firstDate:DateTime(now.year,now.month,now.day),lastDate:DateTime(now.year+2),initialDate:isStart?(start??now):(end??start??now));
    if(d!=null)setState(()=>isStart?start=d:end=d);
  }
  @override Widget build(BuildContext context) {
    final c=context.watch<HrmsController>();
    return ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Apply for leave',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'Leave type',border:OutlineInputBorder()),items:['Casual','Sick'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>type=v??'Casual')),
        const SizedBox(height:10),
        Row(children:[
          Expanded(child:OutlinedButton(onPressed:()=>pick(true),child:Text(start==null?'Start date':DateFormat.yMMMd().format(start!)))),
          const SizedBox(width:8),Expanded(child:OutlinedButton(onPressed:()=>pick(false),child:Text(end==null?'End date':DateFormat.yMMMd().format(end!)))),
        ]),
        const SizedBox(height:10),
        TextField(controller:reason,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Reason',border:OutlineInputBorder())),
        const SizedBox(height:12),
        SizedBox(width:double.infinity,child:FilledButton(
          onPressed:submitting?null:() async {
            if(start==null||end==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Select start and end dates.')));return;}
            setState(()=>submitting=true);
            final request=LeaveRequest(id:const Uuid().v4(),type:type,reason:reason.text,startDate:start!,endDate:end!);
            final error=await c.submitLeave(request);
            if(!mounted)return; setState(()=>submitting=false);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(error??'Leave submitted successfully.')));
            if(error==null){reason.clear();setState(()=>start=null);setState(()=>end=null);}
          },child:Text(submitting?'Submitting…':'Submit leave request'))),
        const SizedBox(height:8),Text('Available balance: ${c.balance} days'),
      ]))),
      const SizedBox(height:16),const Text('Leave requests',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      if(c.leaves.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('No leave requests found.'))),
      ...c.leaves.map((l)=>Card(child:ListTile(
        title:Text('${l.type} • ${l.days} day(s)'),
        subtitle:Text('${DateFormat.yMMMd().format(l.startDate)} – ${DateFormat.yMMMd().format(l.endDate)}\n${l.reason}'),
        isThreeLine:true,trailing:Text(l.status.name.toUpperCase(),style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold)),
      ))),
    ]);
  }
}
