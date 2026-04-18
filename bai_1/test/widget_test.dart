import 'package:flutter_test/flutter_test.dart';
import 'package:bai_1/main.dart';

void main() {
  testWidgets('Media Picker App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MediaPickerApp());

    expect(find.text('Chưa chọn ảnh hoặc video.'), findsOneWidget);
  });
}