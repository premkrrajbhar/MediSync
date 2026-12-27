import 'package:flutter_test/flutter_test.dart';

import 'package:medisync/main.dart';

void main() {
  testWidgets('MediSync dashboard loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MediSyncApp());
    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(find.text("Today's schedule"), findsOneWidget);
  });
}
