import 'package:flutter_test/flutter_test.dart';
import 'package:canteen_go/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CanteenGo menampilkan pilihan kantin', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CanteenGoApp());

    expect(find.text('Mulai'), findsOneWidget);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    expect(find.text('CanteenGo'), findsOneWidget);
    expect(find.text('Pilih Kantin'), findsOneWidget);
    expect(find.text('Kantin Nasi'), findsOneWidget);
    expect(find.text('Kantin Mi & Bakso'), findsOneWidget);
    expect(find.text('Kantin Minuman'), findsOneWidget);
  });
}
