// Run: dart run mock_api/server.dart
// Mock API scenarios: ?scenario=slow|timeout|server_error|duplicate|leave_reject
import 'dart:async';
import 'dart:convert';
import 'dart:io';

final events=<String,Map<String,dynamic>>{};
final leaves=<Map<String,dynamic>>[];
Future<void> main() async {
  final server=await HttpServer.bind(InternetAddress.anyIPv4,8080);
  print('REBS mock API listening on :8080');
  await for(final req in server) {
    final scenario=req.uri.queryParameters['scenario']??'success';
    if(scenario=='slow') await Future.delayed(const Duration(seconds:5));
    if(scenario=='timeout') { await Future.delayed(const Duration(seconds:12)); }
    if(scenario=='server_error') { await _send(req,500,{'message':'Simulated server error'}); continue; }
    if(req.method=='GET'&&req.uri.path=='/employee/me') {
      await _send(req,200,{'id':'REBS-1001','name':'Farseen Thaj K','department':'Engineering','officeName':'REBS Main Office','officeLatitude':10.8505,'officeLongitude':76.2711});
    } else if(req.method=='GET'&&req.uri.path=='/attendance') {
      final month=req.uri.queryParameters['month'] ?? '';
      final grouped=<String,Map<String,dynamic>>{};
      for(final event in events.values) {
        final stamp=DateTime.parse(event['timestamp'] as String);
        final key='${stamp.year}-${stamp.month.toString().padLeft(2,'0')}-${stamp.day.toString().padLeft(2,'0')}';
        if(month.isNotEmpty && !key.startsWith(month)) continue;
        final row=grouped.putIfAbsent(key,()=>{'date':stamp.toIso8601String(),'checkIn':null,'checkOut':null});
        if(event['type']=='check_in') row['checkIn']=stamp.toIso8601String();
        if(event['type']=='check_out') row['checkOut']=stamp.toIso8601String();
      }
      final rows=grouped.values.toList()..sort((a,b)=>(b['date'] as String).compareTo(a['date'] as String));
      await _send(req,200,{'records':rows});
    } else if(req.method=='GET'&&req.uri.path=='/leave/balance') {
      await _send(req,200,{'available':12});
    } else if(req.method=='GET'&&req.uri.path=='/leave/requests') {
      await _send(req,200,{'requests':leaves});
    } else if(req.method=='POST'&&req.uri.path=='/attendance/events') {
      final body=jsonDecode(await utf8.decoder.bind(req).join()) as Map<String,dynamic>;
      final key=req.headers.value('Idempotency-Key')??body['id'];
      // Idempotency lookup must happen before business-conflict detection.
      // A retry with the same key returns the original success, even after a timeout.
      if(events.containsKey(key)) { await _send(req,200,{'ok':true,'duplicate':true}); continue; }
      if(scenario=='duplicate'||events.values.any((e)=>e['type']==body['type']&&e['timestamp'].toString().substring(0,10)==body['timestamp'].toString().substring(0,10))) {
        await _send(req,409,{'message':'Attendance already exists'}); continue;
      }
      events[key]=body; await _send(req,200,{'ok':true});
    } else if(req.method=='POST'&&req.uri.path=='/leave/requests') {
      final body=jsonDecode(await utf8.decoder.bind(req).join()) as Map<String,dynamic>;
      if(scenario=='leave_reject') { await _send(req,422,{'message':'Leave rejected by mock validation'}); continue; }
      leaves.add(body); await _send(req,201,{'ok':true});
    } else { await _send(req,404,{'message':'Not found'}); }
  }
}
Future<void> _send(HttpRequest req,int code,Object body) async {
  req.response.statusCode=code; req.response.headers.contentType=ContentType.json;
  req.response.write(jsonEncode(body)); await req.response.close();
}
