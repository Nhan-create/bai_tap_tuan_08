import 'package:flutter_test/flutter_test.dart';
import 'package:bai_3/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const VideoRecorderApp());
    expect(find.text('Video Recorder & Playback'), findsOneWidget);
  });
}