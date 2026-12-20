import '../../data/location_service.dart';
import '../../domain/models.dart';

abstract class HrmsEvent {
  const HrmsEvent();
}

class DashboardLoadRequested extends HrmsEvent {
  const DashboardLoadRequested();
}

class DashboardRefreshRequested extends HrmsEvent {
  const DashboardRefreshRequested();
}

class AttendanceActionRequested extends HrmsEvent {
  final String type;
  final LocationResult? simulated;
  const AttendanceActionRequested(this.type, {this.simulated});
}

class SyncRequested extends HrmsEvent {
  const SyncRequested();
}

class LeaveSubmissionRequested extends HrmsEvent {
  final LeaveRequest request;
  const LeaveSubmissionRequested(this.request);
}
