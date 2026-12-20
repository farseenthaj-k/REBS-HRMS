import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../domain/hrms_repository.dart';
import '../../domain/models.dart';
import 'hrms_event.dart';
import 'hrms_state.dart';

class HrmsBloc extends Bloc<HrmsEvent, HrmsState> {
  final HrmsRepository repository;

  HrmsBloc(this.repository) : super(const HrmsState()) {
    // One sequential event stream prevents a refresh, attendance action, and sync
    // from mutating the same persisted queue at the same time.
    on<HrmsEvent>((event, emit) async {
      if (event is DashboardLoadRequested || event is DashboardRefreshRequested) {
        await _loadDashboard(emit);
      } else if (event is AttendanceActionRequested) {
        await _onAttendance(event, emit);
      } else if (event is SyncRequested) {
        await _onSync(event, emit);
      } else if (event is LeaveSubmissionRequested) {
        await _onLeaveSubmission(event, emit);
      }
    }, transformer: sequential());
  }

  Future<void> _loadDashboard(Emitter<HrmsState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    await repository.loadCached();
    _emitRepositoryData(emit);
    try {
      await repository.refresh();
      emit(state.copyWith(isOffline: false, isLoading: false, clearError: true));
    } catch (_) {
      emit(state.copyWith(isOffline: true, isLoading: false,
        error: 'Could not refresh from server. Showing saved data.'));
    }
    _emitRepositoryData(emit);
  }

  Future<void> _onAttendance(AttendanceActionRequested event, Emitter<HrmsState> emit) async {
    emit(state.copyWith(clearMessage: true));
    try {
      await repository.createAttendance(event.type, simulated: event.simulated);
      _emitRepositoryData(emit);
      emit(state.copyWith(message:
        '${event.type == 'check_in' ? 'Check-in' : 'Check-out'} saved locally. ${state.isOffline ? 'Pending sync.' : 'Ready to sync.'}'));
      if (!state.isOffline) await _performSync(emit);
    } catch (e) {
      emit(state.copyWith(message: e.toString().replaceFirst('Exception: ', '')));
    }
    _emitRepositoryData(emit);
  }

  Future<void> _onSync(SyncRequested event, Emitter<HrmsState> emit) => _performSync(emit);

  Future<void> _performSync(Emitter<HrmsState> emit) async {
    emit(state.copyWith(isSyncing: true));
    await repository.syncPending();
    try {
      await repository.refresh();
      emit(state.copyWith(isOffline: false));
    } catch (_) {
      emit(state.copyWith(isOffline: true));
    }
    emit(state.copyWith(isSyncing: false));
    _emitRepositoryData(emit);
  }

  Future<void> _onLeaveSubmission(LeaveSubmissionRequested event, Emitter<HrmsState> emit) async {
    emit(state.copyWith(isSubmittingLeave: true, clearLeaveError: true, clearLeaveMessage: true));
    try {
      await repository.applyLeave(event.request);
      emit(state.copyWith(isSubmittingLeave: false, leaveMessage: 'Leave request submitted.'));
    } catch (e) {
      emit(state.copyWith(isSubmittingLeave: false,
        leaveError: e.toString().replaceFirst('Exception: ', '')));
    }
    _emitRepositoryData(emit);
  }

  void _emitRepositoryData(Emitter<HrmsState> emit) {
    emit(state.copyWith(
      employee: repository.employee,
      records: List.unmodifiable(repository.records),
      events: List.unmodifiable(repository.events),
      leaves: List.unmodifiable(repository.leaves),
      balance: repository.balance,
      todayStatus: repository.todayStatus,
      todayCheckIn: repository.todayCheckIn,
      todayCheckOut: repository.todayCheckOut,
      clearTodayCheckIn: repository.todayCheckIn == null,
      clearTodayCheckOut: repository.todayCheckOut == null,
    ));
  }
}
