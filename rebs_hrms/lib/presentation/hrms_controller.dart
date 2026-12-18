import 'package:flutter/foundation.dart';
import 'package:rebs_hrms/data/location_service.dart';
import '../domain/hrms_repository.dart';
import '../domain/models.dart';

class HrmsController extends ChangeNotifier {
  final HrmsRepository repository;
  HrmsController(this.repository);
  bool isLoading=true, isOffline=false, isSyncing=false;
  String? error, message;
  Employee get employee=>repository.employee;
  List<AttendanceRecord> get records=>repository.records;
  List<AttendanceEvent> get events=>repository.events;
  List<LeaveRequest> get leaves=>repository.leaves;
  int get balance=>repository.balance;
  AttendanceStatus get todayStatus=>repository.todayStatus;
  int get pendingCount=>events.where((e)=>e.syncStatus==SyncStatus.pending).length;
  Future<void> loadDashboard() async {
    isLoading=true; error=null; notifyListeners();
    await repository.loadCached();
    try { await repository.refresh(); isOffline=false; }
    catch(e) { isOffline=true; error='Could not refresh from server. Showing saved data.'; }
    isLoading=false; notifyListeners();
  }
  Future<void> attendance(String type,{LocationResult? simulated}) async {
    message=null;
    try {
      final event=await repository.createAttendance(type,simulated:simulated);
      message='${type=='check_in'?'Check-in':'Check-out'} saved locally. ${isOffline?'Pending sync.':'Ready to sync.'}';
      notifyListeners();
      if(!isOffline) await syncNow();
    } catch(e) { message=e.toString().replaceFirst('Exception: ',''); }
    notifyListeners();
  }
  Future<void> syncNow() async {
    isSyncing=true; notifyListeners();
    await repository.syncPending();
    try { await repository.refresh(); isOffline=false; } catch(_) { isOffline=true; }
    isSyncing=false; notifyListeners();
  }
  Future<String?> submitLeave(LeaveRequest request) async {
    try { await repository.applyLeave(request); message='Leave request submitted.'; notifyListeners(); return null; }
    catch(e) { return e.toString().replaceFirst('Exception: ',''); }
  }
}
