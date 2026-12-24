// P-1.3 - AC-1.3, AC-1.8

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/main.dart';

void main() {
  testWidgets('Başlangıç ekranında PatiYuva yazısı görünmeli', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PatiYuvaApp());

    expect(find.text('PatiYuva'), findsOneWidget);
  });
}
