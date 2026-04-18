!
Dự án Online và Bán sĩ: Bài tập 4 - Simple Audio PlayerBài tập này yêu cầu tạo một ứng dụng cho phép phát file âm thanh nội bộ với các chức năng điều khiển cơ bản gồm: Play, Pause, Stop, Next, và Previous.Bước 1: Chuẩn bị tài nguyên âm thanh (Assets)Tạo một thư mục mới có tên assets/audios nằm ngay tại thư mục gốc của dự án (ngang cấp với thư mục lib).Copy các file nhạc mẫu dạng mp3 vào thư mục này. Để khớp với mã nguồn bên dưới, bạn hãy đặt tên 3 file là sample1.mp3, sample2.mp3, và sample3.mp3 .Bước 2: Cấu hình pubspec.yamlMở file pubspec.yaml để khai báo thư viện audioplayers và cấp quyền truy cập vào thư mục assets. Bạn thêm vào các vị trí tương ứng như sau:YAMLdependencies:
flutter:
sdk: flutter
audioplayers: ^5.2.1

flutter:
uses-material-design: true
assets:
- assets/audios/
Sau khi lưu file, hãy mở terminal và chạy lệnh flutter pub get để tải thư viện về dự án.Bước 3: Viết mã nguồnXóa toàn bộ mã cũ trong file lib/main.dart và dán đoạn mã hoàn chỉnh dưới đây vào. Toàn bộ mã đã được làm sạch và xử lý logic chuyển bài:Dartimport 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
runApp(SimpleAudioPlayer());
}

class SimpleAudioPlayer extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Simple Audio Player',
theme: ThemeData(primarySwatch: Colors.blue),
home: AudioPlayerHome(),
);
}
}

class AudioPlayerHome extends StatefulWidget {
@override
_AudioPlayerHomeState createState() => AudioPlayerHomeState();
}

class AudioPlayerHomeState extends State<AudioPlayerHome> {
late AudioPlayer _audioPlayer;
int _currentSongIndex = 0;
bool _isPlaying = false;

final List<String> _songs = [
'assets/audios/sample1.mp3',
'assets/audios/sample2.mp3',
'assets/audios/sample3.mp3',
];

final List<String> _songTitles = ['sample1', 'sample2', 'sample3'];

@override
void initState() {
super.initState();
_audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      _nextSong();
    });
}

@override
void dispose() {
_audioPlayer.dispose();
super.dispose();
}

Future<void> _playSong() async {
await _audioPlayer.play(
AssetSource(_songs[_currentSongIndex].replaceAll('assets/', '')),
);
setState(() {
_isPlaying = true;
});
}

Future<void> _pauseSong() async {
await _audioPlayer.pause();
setState(() {
_isPlaying = false;
});
}

Future<void> _stopSong() async {
await _audioPlayer.stop();
setState(() {
_isPlaying = false;
});
}

void _nextSong() {
setState(() {
if (_currentSongIndex < _songs.length - 1) {
_currentSongIndex++;
} else {
_currentSongIndex = 0;
}
_stopSong();
_playSong();
});
}

void _previousSong() {
setState(() {
if (_currentSongIndex > 0) {
_currentSongIndex--;
} else {
_currentSongIndex = _songs.length - 1;
}
_stopSong();
_playSong();
});
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text('Simple Audio Player')),
body: Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text(
_songTitles[_currentSongIndex],
style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
),
SizedBox(height: 20),
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
IconButton(
icon: Icon(Icons.skip_previous, size: 40),
onPressed: _previousSong,
),
IconButton(
icon: Icon(
_isPlaying ? Icons.pause : Icons.play_arrow,
size: 40,
),
onPressed: () {
if (_isPlaying) {
_pauseSong();
} else {
_playSong();
}
},
),
IconButton(
icon: Icon(Icons.stop, size: 40),
onPressed: _stopSong,
),
IconButton(
icon: Icon(Icons.skip_next, size: 40),
onPressed: _nextSong,
),
],
),
SizedBox(height: 20),
],
),
),
);
}
}
Bước 4: Khởi chạy ứng dụngChạy lệnh flutter run hoặc nhấn nút Run trên IDE để mở ứng dụng. Nếu ứng dụng báo lỗi không tìm thấy file âm thanh, bạn hãy khởi động lại hoàn toàn tiến trình build (tắt app trên máy ảo đi và chạy lại lệnh flutter run từ đầu) để Flutter nạp thư mục assets mới.