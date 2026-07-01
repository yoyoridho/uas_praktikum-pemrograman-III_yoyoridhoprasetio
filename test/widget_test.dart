import 'package:flutter_test/flutter_test.dart';
import 'package:ukri_laundry_app/main.dart';

void main() {
  testWidgets('Ukri Laundry Manager starts', (WidgetTester tester) async {
    await tester.pumpWidget(const UkriLaundryApp());
    expect(find.byType(UkriLaundryApp), findsOneWidget);
  });
}
