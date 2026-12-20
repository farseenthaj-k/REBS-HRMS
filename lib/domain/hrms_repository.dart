import 'package:uuid/uuid.dart';
import '../data/hrms_api.dart';
import '../data/local_store.dart';
import '../data/location_service.dart';
import 'models.dart';

class HrmsRepository {
  final HrmsApi api; final LocalStore store; final LocationService location;
  final Uuid _uuid=const Uuid();
  HrmsRepository({required this.api,required this.store,required this.location});
  Employee get employee=>store.getEmployee()??const Employee(id:'REBS-1001',name:'Farseen Thaj K',
    department:'Engineering',officeName:'REBS Main Office',officeLatitude:10.8505,officeLongitude:76.2711);
  List<AttendanceRecord> get records=>store.getRecords();
  List<AttendanceEvent> get events=>store.getEvents();
  List<LeaveRequest> get leaves=>store.getLeaves();
  int get balance=>store.getBalance();
  Future<void> loadCached() async {
    if(store.getEmployee()==null) await store.saveEmployee(employee);
  }
  Future<void> refresh() async {
    final e=await api.employee(); await store.saveEmployee(e);
    final now=DateTime.now(); final r=await api.attendance('${now.year}-${now.month.toString().padLeft(2,'0')}');
    await store.saveRecords(r);
    await store.saveBalance(await api.leaveBalance());
    await store.saveLeaves(await api.leaveRequests());
  }
  DateTime? get todayCheckIn {
    final now = DateTime.now();
    final local = events.where((e) => _sameDay(e.timestamp, now) &&
        e.type == 'check_in' && e.syncStatus != SyncStatus.rejected).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    if (local.isNotEmpty) return local.first.timestamp;
    final record = records.where((r) => _sameDay(r.date, now)).firstOrNull;
    return record?.checkIn;
  }

  DateTime? get todayCheckOut {
    final now = DateTime.now();
    final local = events.where((e) => _sameDay(e.timestamp, now) &&
        e.type == 'check_out' && e.syncStatus != SyncStatus.rejected).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    if (local.isNotEmpty) return local.last.timestamp;
    final record = records.where((r) => _sameDay(r.date, now)).firstOrNull;
    return record?.checkOut;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  AttendanceStatus get todayStatus {
    final today=DateTime.now();
    final todays=events.where((e)=>e.timestamp.year==today.year&&e.timestamp.month==today.month&&e.timestamp.day==today.day&&e.syncStatus!=SyncStatus.rejected).toList()
      ..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    if(todays.any((e)=>e.type=='check_out')) return AttendanceStatus.checkedOut;
    if(todays.any((e)=>e.type=='check_in')) return AttendanceStatus.checkedIn;
    final record=records.where((r)=>r.date.year==today.year&&r.date.month==today.month&&r.date.day==today.day).firstOrNull;
    if(record?.checkOut!=null)return AttendanceStatus.checkedOut;
    if(record?.checkIn!=null)return AttendanceStatus.checkedIn;
    return AttendanceStatus.notCheckedIn;
  }
  Future<AttendanceEvent> createAttendance(String type,{LocationResult? simulated}) async {
    final status=todayStatus;
    if(type=='check_in'&&status!=AttendanceStatus.notCheckedIn) throw Exception('You have already checked in today.');
    if(type=='check_out'&&status!=AttendanceStatus.checkedIn) throw Exception('Check in before checking out.');
    final pos=simulated??await location.current();
    final distance=location.distanceMeters(pos.latitude,pos.longitude,employee.officeLatitude,employee.officeLongitude);
    if(distance>200) throw Exception('You are ${distance.toStringAsFixed(0)} m from the office. Attendance is allowed within 200 m.');
    final e=AttendanceEvent(id:_uuid.v4(),employeeId:employee.id,type:type,timestamp:DateTime.now(),
      latitude:pos.latitude,longitude:pos.longitude);
    final updated=[...events,e]..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    await store.saveEvents(updated); return e;
  }
  Future<void> syncPending() async {
    final pending=events.where((e)=>e.syncStatus==SyncStatus.pending).toList()
      ..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    for(final event in pending) {
      try {
        await api.submitAttendance(event);
        await _updateEvent(event.id,SyncStatus.synced);
      } on ApiException catch(e) {
        if(e.statusCode==409) { await _updateEvent(event.id,SyncStatus.rejected,'Attendance already exists on server.'); }
        else { break; } // timeout/5xx: retain same event ID and retry idempotently
      } catch(_) { break; }
    }
  }
  Future<void> _updateEvent(String id,SyncStatus status,[String? message]) async {
    await store.saveEvents(events.map((e)=>e.id==id?e.copyWith(syncStatus:status,message:message):e).toList());
  }
  String? validateLeave({required DateTime start,required DateTime end,required String reason}) {
    final today=DateTime.now(); final s=DateTime(start.year,start.month,start.day), t=DateTime(today.year,today.month,today.day);
    if(s.isBefore(t))return 'Start date cannot be before today.';
    if(end.isBefore(start))return 'End date cannot be before start date.';
    if(reason.trim().length<10)return 'Reason must contain at least 10 non-whitespace characters.';
    final days=end.difference(start).inDays+1;
    if(days>balance)return 'Requested days exceed your available leave balance.';
    for(final l in leaves) {
      if(l.status!=LeaveStatus.rejected && !end.isBefore(l.startDate) && !start.isAfter(l.endDate)) return 'Dates overlap an existing ${l.status.name} leave request.';
    }
    return null;
  }
  Future<void> applyLeave(LeaveRequest request) async {
    final error=validateLeave(start:request.startDate,end:request.endDate,reason:request.reason);
    if(error!=null)throw Exception(error);
    await api.submitLeave(request);
    await store.saveLeaves([request,...leaves]);
  }
}
extension FirstOrNull<T> on Iterable<T> { T? get firstOrNull=>isEmpty?null:first; }
