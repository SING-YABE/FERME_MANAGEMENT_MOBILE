import 'package:flutter_test/flutter_test.dart';
import 'package:farm_management_app/main.dart';

void main() {
  testWidgets('Application démarre', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmManagementApp());

    expect(find.byType(FarmManagementApp), findsOneWidget);
  });
}
