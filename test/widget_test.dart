import 'package:flutter_test/flutter_test.dart';

import 'package:budgeting_app/main.dart'; // Pastikan path ini benar

void main() {
  testWidgets('App has a Budgeting title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our app displays 'Budgeting' title.
    expect(find.text('Budgeting'), findsOneWidget);
    expect(find.text('Fitur Pilihan'), findsOneWidget);
    expect(find.text('Catatan Baru'), findsOneWidget);
    expect(find.text('Target'), findsOneWidget);
  });
}