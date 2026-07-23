// Basic smoke test for MedSecureApp
import 'package:flutter_test/flutter_test.dart';
import 'package:medsecure/main.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MedSecureApp());
  });
}
