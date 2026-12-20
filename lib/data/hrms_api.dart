import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/models.dart';

class ApiException implements Exception {
  final String message; final int? statusCode;
  ApiException(this.message,[this.statusCode]);
  @override String toString()=>message;
}
class HrmsApi {
  final String baseUrl; final http.Client client;
  HrmsApi({required this.baseUrl,http.Client? client}):client=client??http.Client();
  Uri _uri(String path)=>Uri.parse('$baseUrl$path');
  Map<String,String> get _headers=>{'Content-Type':'application/json'};
  Future<dynamic> _request(String method,String path,{Map<String,dynamic>? body,String? idempotencyKey}) async {
    try {
      final headers={..._headers};
      if(idempotencyKey!=null) headers['Idempotency-Key']=idempotencyKey;
      late http.Response r;
      if(method=='GET') { r=await client.get(_uri(path),headers:headers).timeout(const Duration(seconds:8)); }
      else { r=await client.post(_uri(path),headers:headers,body:jsonEncode(body)).timeout(const Duration(seconds:8)); }
      final data=r.body.isEmpty?{}:jsonDecode(r.body);
      if(r.statusCode<200||r.statusCode>=300) throw ApiException(data is Map?(data['message']??'Request failed').toString():'Request failed',r.statusCode);
      return data;
    } on ApiException { rethrow; } catch(e) { throw ApiException('Network error or timeout: $e'); }
  }
  Future<Employee> employee() async=>Employee.fromJson(await _request('GET','/employee/me'));
  Future<List<AttendanceRecord>> attendance(String month) async {
    final d=await _request('GET','/attendance?month=$month');
    return (d['records'] as List).map((e)=>AttendanceRecord.fromJson(e)).toList();
  }
  Future<void> submitAttendance(AttendanceEvent e) async {
    await _request('POST','/attendance/events',body:e.toJson(),idempotencyKey:e.id);
  }
  Future<int> leaveBalance() async=>(await _request('GET','/leave/balance'))['available'] as int;
  Future<List<LeaveRequest>> leaveRequests() async {
    final d=await _request('GET','/leave/requests');
    return (d['requests'] as List).map((e)=>LeaveRequest.fromJson(e)).toList();
  }
  Future<void> submitLeave(LeaveRequest r) async=>_request('POST','/leave/requests',body:r.toJson());
}
