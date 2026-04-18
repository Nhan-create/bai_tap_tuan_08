import 'package:flutter_test/flutter_test.dart';
import 'package:bai_4/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SimpleAudioPlayer());
    expect(find.text('NOW PLAYING'), findsOneWidget);
  });
}