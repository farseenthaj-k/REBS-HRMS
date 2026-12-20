import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app.dart';
import 'data/local_store.dart';
import 'data/hrms_api.dart';
import 'data/location_service.dart';
import 'domain/hrms_repository.dart';
import 'presentation/bloc/hrms_bloc.dart';
import 'presentation/bloc/hrms_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalStore();
  await store.init();
  final api = HrmsApi(baseUrl: const String.fromEnvironment(
    'API_BASE_URL', defaultValue: 'https://speed-outpost-moodiness.ngrok-free.dev',
  ));
  final repository = HrmsRepository(
    api: api, store: store, location: LocationService(),
  );
  runApp(BlocProvider(
    create: (_) => HrmsBloc(repository)..add(const DashboardLoadRequested()),
    child: const RebsApp(),
  ));
}
