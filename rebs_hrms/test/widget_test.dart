import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pending sync state is visible', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(
      body: ListTile(title:Text('Check in'),trailing:Text('Pending Sync')),
    )));
    expect(find.text('Pending Sync'),findsOneWidget);
  });
}
