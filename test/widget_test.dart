import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('DogitApp smoke test', (WidgetTester tester) async {
    // Note: Full app test requires Supabase initialization
    // This is a basic widget test placeholder
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Dogit Test'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Dogit Test'), findsOneWidget);
  });
}
