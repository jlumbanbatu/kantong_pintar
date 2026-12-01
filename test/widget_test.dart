import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_pintar/main.dart';

void main() {
  testWidgets('Menampilkan halaman login Kantong Pintar', (WidgetTester tester) async {
    await tester.pumpWidget(const KantongPintarApp());

    expect(find.text('Kantong Pintar'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}