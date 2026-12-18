import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'data/local_store.dart';
import 'data/hrms_api.dart';
import 'data/location_service.dart';
import 'domain/hrms_repository.dart';
import 'presentation/hrms_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalStore();
  await store.init();
  final api = HrmsApi(baseUrl: const String.fromEnvironment(
    'API_BASE_URL', defaultValue: 'https://speed-outpost-moodiness.ngrok-free.dev'//'http://10.0.2.2:8080',
  ));
  final repository = HrmsRepository(
    api: api, store: store, location: LocationService(),
  );
  runApp(ChangeNotifierProvider(
    create: (_) => HrmsController(repository)..loadDashboard(),
    child: const RebsApp(),
  ));
}
