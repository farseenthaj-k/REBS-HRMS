enum AttendanceStatus { notCheckedIn, checkedIn, checkedOut }
enum SyncStatus { pending, synced, rejected }
enum LeaveStatus { pending, approved, rejected }

class Employee {
  final String id, name, department;
  final String officeName;
  final double officeLatitude, officeLongitude;
  const Employee({required this.id, required this.name, required this.department,
    required this.officeName, required this.officeLatitude, required this.officeLongitude});
  factory Employee.fromJson(Map<String, dynamic> j) => Employee(
    id: j['id'] as String, name: j['name'] as String,
    department: j['department'] as String, officeName: j['officeName'] as String? ?? 'Main Office',
    officeLatitude: (j['officeLatitude'] as num).toDouble(),
    officeLongitude: (j['officeLongitude'] as num).toDouble());
  Map<String, dynamic> toJson() => {'id':id,'name':name,'department':department,
    'officeName':officeName,'officeLatitude':officeLatitude,'officeLongitude':officeLongitude};
}

class AttendanceEvent {
  final String id, employeeId, type;
  final DateTime timestamp;
  final double latitude, longitude;
  final SyncStatus syncStatus;
  final String? message;
  const AttendanceEvent({required this.id, required this.employeeId, required this.type,
    required this.timestamp, required this.latitude, required this.longitude,
    this.syncStatus = SyncStatus.pending, this.message});
  AttendanceEvent copyWith({SyncStatus? syncStatus, String? message}) => AttendanceEvent(
    id:id, employeeId:employeeId, type:type, timestamp:timestamp, latitude:latitude,
    longitude:longitude, syncStatus:syncStatus ?? this.syncStatus, message:message ?? this.message);
  factory AttendanceEvent.fromJson(Map<String,dynamic> j) => AttendanceEvent(
    id:j['id'], employeeId:j['employeeId'], type:j['type'],
    timestamp:DateTime.parse(j['timestamp']), latitude:(j['latitude'] as num).toDouble(),
    longitude:(j['longitude'] as num).toDouble(),
    syncStatus:SyncStatus.values.firstWhere((e)=>e.name==j['syncStatus'], orElse:()=>SyncStatus.pending),
    message:j['message']);
  Map<String,dynamic> toJson()=>{'id':id,'employeeId':employeeId,'type':type,
    'timestamp':timestamp.toIso8601String(),'latitude':latitude,'longitude':longitude,
    'syncStatus':syncStatus.name,'message':message};
}

class AttendanceRecord {
  final DateTime date;
  final DateTime? checkIn, checkOut;
  const AttendanceRecord({required this.date, this.checkIn, this.checkOut});
  factory AttendanceRecord.fromJson(Map<String,dynamic> j)=>AttendanceRecord(
    date:DateTime.parse(j['date']), checkIn:j['checkIn']==null?null:DateTime.parse(j['checkIn']),
    checkOut:j['checkOut']==null?null:DateTime.parse(j['checkOut']));
  Map<String,dynamic> toJson()=>{'date':date.toIso8601String(),
    'checkIn':checkIn?.toIso8601String(),'checkOut':checkOut?.toIso8601String()};
}

class LeaveRequest {
  final String id, type, reason;
  final DateTime startDate, endDate;
  final LeaveStatus status;
  const LeaveRequest({required this.id, required this.type, required this.reason,
    required this.startDate, required this.endDate, this.status=LeaveStatus.pending});
  factory LeaveRequest.fromJson(Map<String,dynamic> j)=>LeaveRequest(
    id:j['id'],type:j['type'],reason:j['reason'],startDate:DateTime.parse(j['startDate']),
    endDate:DateTime.parse(j['endDate']),
    status:LeaveStatus.values.firstWhere((e)=>e.name==j['status'],orElse:()=>LeaveStatus.pending));
  Map<String,dynamic> toJson()=>{'id':id,'type':type,'reason':reason,
    'startDate':startDate.toIso8601String(),'endDate':endDate.toIso8601String(),'status':status.name};
  int get days => endDate.difference(startDate).inDays + 1;
}
