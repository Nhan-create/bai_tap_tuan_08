import 'package:flutter_test/flutter_test.dart';
import 'package:bai_2/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const PhotoCaptureApp());
    expect(find.text('Photo Capture & Preview'), findsOneWidget);
  });
}