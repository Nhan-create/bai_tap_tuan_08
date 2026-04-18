Dưới đây là hướng dẫn chi tiết từng bước để bạn thực hiện Bài tập 3: Video Recorder & Playback dựa trên tài liệu.

Ứng dụng này sẽ tập trung vào việc xử lý video: cho phép người dùng quay video trực tiếp từ camera hoặc chọn một video có sẵn trong thư viện, sau đó hiển thị và cho phép phát/tạm dừng (play/pause) ngay trên màn hình.

Bước 1: Cài đặt thư viện
Đảm bảo file pubspec.yaml của bạn đã được thêm các package cần thiết (tương tự như các bài trước). Cụ thể ở phần dependencies:

YAML
dependencies:
flutter:
sdk: flutter
image_picker: ^0.8.7+4
permission_handler: ^11.2.0
video_player: ^2.5.1
Chạy lệnh flutter pub get trong terminal để cài đặt.

Bước 2: Cấp quyền truy cập
Ứng dụng cần quyền sử dụng Camera, Microphone (để thu âm khi quay video) và bộ nhớ (Storage/Photos). Nếu bạn đang tiếp tục làm trên project cũ của Bài 1 và 2 thì phần quyền này đã được cấu hình sẵn.

Nếu làm trên project mới, bạn cần khai báo:

Android: Thêm CAMERA, READ_EXTERNAL_STORAGE, WRITE_EXTERNAL_STORAGE và RECORD_AUDIO vào file AndroidManifest.xml.

iOS: Thêm NSCameraUsageDescription, NSPhotoLibraryUsageDescription và NSMicrophoneUsageDescription vào file Info.plist.

Bước 3: Viết mã nguồn giao diện và xử lý logic
Dưới đây là mã nguồn hoàn chỉnh cho file main.dart của Bài tập 3. Toàn bộ mã đã được làm sạch và tuân thủ tuyệt đối quy tắc không ghi chú.

Dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

void main() {
runApp(VideoRecorderApp());
}

class VideoRecorderApp extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Video Recorder & Playback',
theme: ThemeData(primarySwatch: Colors.purple),
home: VideoRecorderHome(),
);
}
}

class VideoRecorderHome extends StatefulWidget {
@override
_VideoRecorderHomeState createState() => VideoRecorderHomeState();
}

class VideoRecorderHomeState extends State<VideoRecorderHome> {
File? _videoFile;
VideoPlayerController? _videoController;
final ImagePicker _picker = ImagePicker();

Future<void> _requestPermission(Permission permission) async {
if (await permission.isDenied) {
await permission.request();
}
}

Future<void> _pickVideoFromGallery() async {
await _requestPermission(Permission.photos);
final XFile? pickedFile = await _picker.pickVideo(
source: ImageSource.gallery,
);
if (pickedFile != null) {
_loadVideo(File(pickedFile.path));
}
}

Future<void> _recordVideoFromCamera() async {
await _requestPermission(Permission.camera);
await _requestPermission(Permission.microphone);
final XFile? recordedFile = await _picker.pickVideo(
source: ImageSource.camera,
);
if (recordedFile != null) {
_loadVideo(File(recordedFile.path));
}
}

void _loadVideo(File videoFile) {
setState(() {
_videoFile = videoFile;
_videoController?.dispose();
_videoController = VideoPlayerController.file(_videoFile!)
..initialize().then((_) {
setState(() {});
_videoController!.play();
});
});
}

@override
void dispose() {
_videoController?.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text('Video Recorder & Playback')),
body: SingleChildScrollView(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
SizedBox(height: 20),
_videoController != null && _videoController!.value.isInitialized
? AspectRatio(
aspectRatio: _videoController!.value.aspectRatio,
child: VideoPlayer(_videoController!),
)
: Container(
height: 200,
child: Center(child: Text('Chưa có video nào được chọn.')),
),
SizedBox(height: 20),
if (_videoController != null)
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
ElevatedButton(
onPressed: () {
setState(() {
_videoController!.value.isPlaying
? _videoController!.pause()
: _videoController!.play();
});
},
child: Icon(
_videoController!.value.isPlaying
? Icons.pause
: Icons.play_arrow,
),
),
],
),
SizedBox(height: 20),
ElevatedButton(
onPressed: _pickVideoFromGallery,
child: Text('Chọn video từ Gallery'),
),
ElevatedButton(
onPressed: _recordVideoFromCamera,
child: Text('Quay video từ Camera'),
),
],
),
),
);
}
}
Bước 4: Khởi chạy và kiểm tra
Chạy lệnh flutter run để mở ứng dụng lên thiết bị ảo hoặc thiết bị thật. Bạn có thể thử nghiệm bằng cách bấm nút "Quay video từ Camera" hoặc tải một đoạn video ngắn chuẩn mp4 có sẵn vào máy ảo để thử nghiệm chức năng "Chọn video từ Gallery". Dưới khung hiển thị video sẽ xuất hiện nút bấm Play/Pause tự động thay đổi trạng thái icon dựa trên việc video đang chạy hay đang dừng.