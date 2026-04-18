Bài tập 2. Tạo ứng dụng “Photo Capture & Preview” cho phép
- Chụp ảnh từ camera hoặc chọn từ gallery.
!
- [img.png](img.png)


- [img_1.png](img_1.png)
- Hướng dẫn Xây dựng Ứng dụng Media Picker (Flutter)

Ứng dụng cho phép chọn ảnh/video từ thư viện hoặc chụp trực tiếp từ camera và hiển thị lên giao diện.

---

## Bước 1: Cài đặt các package

1. Tạo project mới dạng **Empty Application**.
2. Thêm các dependencies vào file `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  image_picker: ^0.8.7+4
  permission_handler: ^11.2.0
  video_player: ^2.5.1
Chạy lệnh cài đặt trong terminal:

Bash
flutter pub get
Lưu ý: Nếu gặp lỗi package trên Windows, hãy bật Developer Mode bằng cách chạy lệnh: start ms-settings:developers

Bước 2: Cấu hình quyền truy cập
a. Đối với Android
Mở file android/app/src/main/AndroidManifest.xml và thêm các dòng sau:

XML
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
Mẹo: Nếu file không cập nhật quyền, hãy chạy: flutter clean -> flutter pub get -> flutter run.
- Hiển thị ảnh vừa chụp/chọn và cho phép xem trước toàn màn hình khi nhấn vào
  ảnh
  Gợi ý:
- Tạo ứng dụng “Photo Capture & Preview”, cài đặt các package như bài tập 1.
- Cấu hình cấp quyền cho cho ứng dụng trên Android
- Viết mã code:
  import 'dart:io';
  import 'package:flutter/material.dart';
  import 'package:image_picker/image_picker.dart';
  import 'package:permission_handler/permission_handler.dart';
  void main() {
  runApp(PhotoCaptureApp());
  }
  class PhotoCaptureApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
  return MaterialApp(
  title: 'Photo Capture & Preview',
  theme: ThemeData(primarySwatch: Colors.green),
  home: PhotoCaptureHome(),
  );
  }
  }
  class PhotoCaptureHome extends StatefulWidget {
  @override
  _PhotoCaptureHomeState createState() => _PhotoCaptureHomeState();
  }
  class _PhotoCaptureHomeState extends State<PhotoCaptureHome> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  // Yêu cầu quyền
  Future<void> _requestPermission(Permission permission) async {
  if (await permission.isDenied) {
  await permission.request();
  }
  }
  // Chọn ảnh từ gallery
  Future<void> _pickImageFromGallery() async {
  await _requestPermission(Permission.photos);
  final XFile? pickedFile = await _picker.pickImage(source:
  ImageSource.gallery);
  if (pickedFile != null) {
  setState(() {

Trang 13
_imageFile = File(pickedFile.path);
});
}
}
// Chụp ảnh từ camera
Future<void> _captureImageFromCamera() async {
await _requestPermission(Permission.camera);
final XFile? capturedFile = await _picker.pickImage(source:
ImageSource.camera);
if (capturedFile != null) {
setState(() {
_imageFile = File(capturedFile.path);
});
}
}
// Xem trước ảnh toàn màn hình
void _showFullScreenPreview(BuildContext context) {
if (_imageFile != null) {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => FullScreenImage(imageFile: _imageFile!),
),
);
}
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text('Photo Capture & Preview')),
body: Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
_imageFile == null
? Text('Chưa có ảnh nào được chọn.')
: GestureDetector(
onTap: () => _showFullScreenPreview(context),
child: Image.file(_imageFile!, height: 300),
),
SizedBox(height: 20),
ElevatedButton(
onPressed: _pickImageFromGallery,
child: Text('Chọn ảnh từ Gallery'),
),
ElevatedButton(
onPressed: _captureImageFromCamera,
child: Text('Chụp ảnh từ Camera'),
),

Trang 14
],
),
),
);
}
}
// Widget xem trước toàn màn hình
class FullScreenImage extends StatelessWidget {
final File imageFile;
FullScreenImage({required this.imageFile});
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text('Xem trước')),
body: Center(
child: Image.file(imageFile),
),
);
}
}
- Màn hình hiển thị:

Màn hình chính Xem ảnh lấy từ gallery