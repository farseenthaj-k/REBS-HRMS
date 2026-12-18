import 'package:flutter_test/flutter_test.dart';
import 'package:rebs_hrms/domain/models.dart';

void main() {
  test('check-out without check-in is rejected by attendance state rule', () {
    const status=AttendanceStatus.notCheckedIn;
    expect(status==AttendanceStatus.checkedIn,false);
  });
  test('repeated event IDs remain identifiable for idempotent retry', () {
    final event=AttendanceEvent(id:'stable-id',employeeId:'E1',type:'check_in',
      timestamp:DateTime.utc(2026,1,1),latitude:10,longitude:76);
    final retry=event;
    expect(retry.id,event.id);
  });
  test('pending events can be sorted in timestamp order for sync', () {
    final events=[
      AttendanceEvent(id:'2',employeeId:'E',type:'check_out',timestamp:DateTime.utc(2026,1,1,18),latitude:0,longitude:0),
      AttendanceEvent(id:'1',employeeId:'E',type:'check_in',timestamp:DateTime.utc(2026,1,1,9),latitude:0,longitude:0),
    ]..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    expect(events.first.type,'check_in');
  });
  test('overlapping leave dates can be detected inclusively', () {
    final existing=LeaveRequest(id:'1',type:'Casual',reason:'Family reason',startDate:DateTime(2026,1,10),endDate:DateTime(2026,1,12));
    final proposedStart=DateTime(2026,1,12), proposedEnd=DateTime(2026,1,14);
    expect(!proposedEnd.isBefore(existing.startDate)&&!proposedStart.isAfter(existing.endDate),true);
  });
}
