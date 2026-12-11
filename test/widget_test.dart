import 'package:flutter_test/flutter_test.dart';

import 'package:toko_sepatu/main.dart';

void main() {
  testWidgets('Splash lalu pindah ke Login', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Toko Sepatu'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
  });
}
