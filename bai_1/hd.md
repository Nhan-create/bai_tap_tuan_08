# Hướng dẫn Xây dựng Ứng dụng Media Picker (Flutter)
![img_2.png](img_2.png)
![img.png](img.png)
![img_1.png](img_1.png)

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

b. Đối với iOS
Mở file ios/Runner/Info.plist và thêm:

XML
<key>NSCameraUsageDescription</key>
<string>Ứng dụng cần truy cập camera để chụp ảnh và quay video.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Ứng dụng cần truy cập thư viện để chọn ảnh và video.</string>
<key>NSMicrophoneUsageDescription</key>
<string>Ứng dụng cần truy cập micro để quay video có âm thanh.</string>
Bước 3: Thiết kế giao diện và xử lý logic
1. File lib/main.dart
Dart
import 'package:flutter/material.dart';
import 'media_picker_home.dart';

void main() {
  runApp(const MediaPickerApp());
}

class MediaPickerApp extends StatelessWidget {
  const MediaPickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Picker App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MediaPickerHome(),
    );
  }
}
2. File lib/media_picker_home.dart
Dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

class MediaPickerHome extends StatefulWidget {
  const MediaPickerHome({super.key});

  @override
  State<MediaPickerHome> createState() => _MediaPickerHomeState();
}

class _MediaPickerHomeState extends State<MediaPickerHome> {
  File? _mediaFile;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  Future<void> _requestPermission(Permission permission) async {
    if (await permission.isDenied) {
      await permission.request();
    }
  }

  Future<void> _pickMedia(ImageSource source, bool isVideo) async {
    await _requestPermission(
      isVideo ? Permission.storage : Permission.photos,
    );

    final XFile? pickedFile = isVideo
        ? await _picker.pickVideo(source: source)
        : await _picker.pickImage(
            source: source,
            imageQuality: 100,
            maxWidth: 1920,
            maxHeight: 1080,
          );

    if (pickedFile != null) {
      setState(() {
        _mediaFile = File(pickedFile.path);
        if (_mediaFile!.path.endsWith('.mp4')) {
          _videoController?.dispose();
          _videoController = VideoPlayerController.file(_mediaFile!);
          _videoController!.initialize().then((_) {
            setState(() {});
            _videoController!.play();
          });
        } else {
          _videoController?.dispose();
          _videoController = null;
        }
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No media selected')),
        );
      }
    }
  }

  Future<void> _captureMedia(bool isVideo) async {
    await _requestPermission(Permission.camera);
    if (isVideo) {
      await _requestPermission(Permission.microphone);
    }

    final XFile? capturedFile = isVideo
        ? await _picker.pickVideo(source: ImageSource.camera)
        : await _picker.pickImage(source: ImageSource.camera);

    if (capturedFile != null) {
      setState(() {
        _mediaFile = File(capturedFile.path);
        if (isVideo) {
          _videoController?.dispose();
          _videoController = VideoPlayerController.file(_mediaFile!);
          _videoController!.initialize().then((_) {
            setState(() {});
            _videoController!.play();
          });
        } else {
          _videoController?.dispose();
          _videoController = null;
        }
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No media captured')),
        );
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Media Picker App')),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 30, width: 30),
            _mediaFile == null
                ? const Text('Chưa chọn ảnh hoặc video.')
                : _videoController != null &&
                        _videoController!.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      )
                    : Image.file(_mediaFile!, height: 300),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _pickMedia(ImageSource.gallery, false),
              child: const Text('Chọn ảnh từ Gallery'),
            ),
            ElevatedButton(
              onPressed: () => _captureMedia(false),
              child: const Text('Chụp ảnh từ Camera'),
            ),
            ElevatedButton(
              onPressed: () => _pickMedia(ImageSource.gallery, true),
              child: const Text('Chọn video từ Gallery'),
            ),
            ElevatedButton(
              onPressed: () => _captureMedia(true),
              child: const Text('Quay video từ Camera'),
            ),
          ],
        ),
      ),
    );
  }
}
Bước 4: Chuẩn bị dữ liệu test (Máy ảo)
Để test trên máy ảo Android, bạn cần đưa file ảnh/video vào thiết bị:

Mở Device Explorer trong Android Studio.

Tìm đến đường dẫn: sdcard/Pictures/.

Chuột phải chọn Upload để đưa file từ máy tính vào máy ảo.