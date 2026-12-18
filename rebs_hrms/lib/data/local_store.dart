import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models.dart';

class LocalStore {
  late SharedPreferences _prefs;
  Future<void> init() async { _prefs = await SharedPreferences.getInstance(); }
  static const _employee='employee', _records='records', _events='events', _leaves='leaves', _balance='balance';
  Future<void> saveEmployee(Employee e) async => _prefs.setString(_employee,jsonEncode(e.toJson()));
  Employee? getEmployee() { final s=_prefs.getString(_employee); return s==null?null:Employee.fromJson(jsonDecode(s)); }
  Future<void> saveRecords(List<AttendanceRecord> v) async => _prefs.setString(_records,jsonEncode(v.map((e)=>e.toJson()).toList()));
  List<AttendanceRecord> getRecords()=>((_prefs.getString(_records)==null)?[]:(jsonDecode(_prefs.getString(_records)!) as List).map((e)=>AttendanceRecord.fromJson(e)).toList());
  Future<void> saveEvents(List<AttendanceEvent> v) async => _prefs.setString(_events,jsonEncode(v.map((e)=>e.toJson()).toList()));
  List<AttendanceEvent> getEvents()=>((_prefs.getString(_events)==null)?[]:(jsonDecode(_prefs.getString(_events)!) as List).map((e)=>AttendanceEvent.fromJson(e)).toList());
  Future<void> saveLeaves(List<LeaveRequest> v) async => _prefs.setString(_leaves,jsonEncode(v.map((e)=>e.toJson()).toList()));
  List<LeaveRequest> getLeaves()=>((_prefs.getString(_leaves)==null)?[]:(jsonDecode(_prefs.getString(_leaves)!) as List).map((e)=>LeaveRequest.fromJson(e)).toList());
  Future<void> saveBalance(int value) async => _prefs.setInt(_balance,value);
  int getBalance()=>_prefs.getInt(_balance)??12;
}
