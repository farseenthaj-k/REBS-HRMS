import '../../domain/models.dart';

class HrmsState {
  final bool isLoading;
  final bool isOffline;
  final bool isSyncing;
  final bool isSubmittingLeave;
  final String? error;
  final String? message;
  final String? leaveError;
  final String? leaveMessage;
  final Employee employee;
  final List<AttendanceRecord> records;
  final List<AttendanceEvent> events;
  final List<LeaveRequest> leaves;
  final int balance;
  final AttendanceStatus todayStatus;
  final DateTime? todayCheckIn;
  final DateTime? todayCheckOut;

  const HrmsState({
    this.isLoading = true,
    this.isOffline = false,
    this.isSyncing = false,
    this.isSubmittingLeave = false,
    this.error,
    this.message,
    this.leaveError,
    this.leaveMessage,
    this.employee = const Employee(
      id: 'REBS-1001', name: 'Farseen Thaj K', department: 'Engineering',
      officeName: 'REBS Main Office', officeLatitude: 10.8505,
      officeLongitude: 76.2711,
    ),
    this.records = const [],
    this.events = const [],
    this.leaves = const [],
    this.balance = 12,
    this.todayStatus = AttendanceStatus.notCheckedIn,
    this.todayCheckIn,
    this.todayCheckOut,
  });

  int get pendingCount => events.where((e) => e.syncStatus == SyncStatus.pending).length;

  HrmsState copyWith({
    bool? isLoading,
    bool? isOffline,
    bool? isSyncing,
    bool? isSubmittingLeave,
    String? error,
    bool clearError = false,
    String? message,
    bool clearMessage = false,
    String? leaveError,
    bool clearLeaveError = false,
    String? leaveMessage,
    bool clearLeaveMessage = false,
    Employee? employee,
    List<AttendanceRecord>? records,
    List<AttendanceEvent>? events,
    List<LeaveRequest>? leaves,
    int? balance,
    AttendanceStatus? todayStatus,
    DateTime? todayCheckIn,
    bool clearTodayCheckIn = false,
    DateTime? todayCheckOut,
    bool clearTodayCheckOut = false,
  }) => HrmsState(
    isLoading: isLoading ?? this.isLoading,
    isOffline: isOffline ?? this.isOffline,
    isSyncing: isSyncing ?? this.isSyncing,
    isSubmittingLeave: isSubmittingLeave ?? this.isSubmittingLeave,
    error: clearError ? null : error ?? this.error,
    message: clearMessage ? null : message ?? this.message,
    leaveError: clearLeaveError ? null : leaveError ?? this.leaveError,
    leaveMessage: clearLeaveMessage ? null : leaveMessage ?? this.leaveMessage,
    employee: employee ?? this.employee,
    records: records ?? this.records,
    events: events ?? this.events,
    leaves: leaves ?? this.leaves,
    balance: balance ?? this.balance,
    todayStatus: todayStatus ?? this.todayStatus,
    todayCheckIn: clearTodayCheckIn ? null : todayCheckIn ?? this.todayCheckIn,
    todayCheckOut: clearTodayCheckOut ? null : todayCheckOut ?? this.todayCheckOut,
  );
}
