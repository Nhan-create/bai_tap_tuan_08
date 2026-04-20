import 'package:flutter_test/flutter_test.dart';
import 'package:bai_5/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MusicPlayerApp());
    expect(find.text('NTN MUSIC'), findsOneWidget);
  });
}