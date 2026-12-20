import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../domain/models.dart';
import '../bloc/hrms_bloc.dart';
import '../bloc/hrms_event.dart';
import '../bloc/hrms_state.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});
  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  String type = 'Casual';
  DateTime? start, end;
  final reason = TextEditingController();
  String? _lastLeaveFeedback;

  @override
  void dispose() { reason.dispose(); super.dispose(); }

  Future<void> pick(bool isStart) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDate: isStart ? (start ?? now) : (end ?? start ?? now),
    );
    if (d != null) setState(() => isStart ? start = d : end = d);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HrmsBloc, HrmsState>(
      listenWhen: (previous, current) =>
        previous.leaveMessage != current.leaveMessage || previous.leaveError != current.leaveError,
      listener: (context, state) {
        final feedback = state.leaveError ?? state.leaveMessage;
        if (feedback == null) { _lastLeaveFeedback = null; return; }
        if (feedback == _lastLeaveFeedback) return;
        _lastLeaveFeedback = feedback;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          state.leaveError ?? 'Leave submitted successfully.',
        )));
        if (state.leaveMessage != null) {
          reason.clear();
          setState(() { start = null; end = null; });
        }
      },
      child: BlocBuilder<HrmsBloc, HrmsState>(
        builder: (context, state) => ListView(padding: const EdgeInsets.all(16), children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Apply for leave', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'Leave type', border: OutlineInputBorder()),
                items: ['Casual', 'Sick'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (v) => setState(() => type = v ?? 'Casual'),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => pick(true), child: Text(
                  start == null ? 'Start date' : DateFormat.yMMMd().format(start!),
                ))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: () => pick(false), child: Text(
                  end == null ? 'End date' : DateFormat.yMMMd().format(end!),
                ))),
              ]),
              const SizedBox(height: 10),
              TextField(controller: reason, minLines: 2, maxLines: 4,
                decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: state.isSubmittingLeave ? null : () {
                  if (start == null || end == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Select start and end dates.'),
                    ));
                    return;
                  }
                  final request = LeaveRequest(
                    id: const Uuid().v4(), type: type, reason: reason.text,
                    startDate: start!, endDate: end!,
                  );
                  context.read<HrmsBloc>().add(LeaveSubmissionRequested(request));
                },
                child: Text(state.isSubmittingLeave ? 'Submitting…' : 'Submit leave request'),
              )),
              const SizedBox(height: 8),
              Text('Available balance: ${state.balance} days'),
            ],
          ))),
          const SizedBox(height: 16),
          const Text('Leave requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (state.leaves.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No leave requests found.'))),
          ...state.leaves.map((l) => Card(child: ListTile(
            title: Text('${l.type} • ${l.days} day(s)'),
            subtitle: Text('${DateFormat.yMMMd().format(l.startDate)} – ${DateFormat.yMMMd().format(l.endDate)}\n${l.reason}'),
            isThreeLine: true,
            trailing: Text(l.status.name.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ))),
        ]),
      ),
    );
  }
}
