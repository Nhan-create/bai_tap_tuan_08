# Ý tưởng và Chức năng chính của Ứng dụng

Ứng dụng **Skyline Music Player** được xây dựng với phong cách thiết kế **Neon/Synthwave**, mang lại một trải nghiệm nghe nhạc hiện đại, rực rỡ và đầy cá tính. Mục tiêu của dự án là kết hợp giữa sự cổ điển của đĩa than và công nghệ tương lai qua các hiệu ứng thị giác mạnh mẽ.

### Các Chức Năng Nổi Bật:
*   **Phong cách Neon Skyline:** Sử dụng tông màu đen sâu (Deep Black) làm nền để làm nổi bật các chi tiết màu hồng Neon, tạo không gian âm nhạc sống động.
*   **Hiệu ứng Đĩa nhạc xoay (Rotating Disc):** Ảnh bìa album của từng bài hát sẽ tự động xoay tròn khi nhạc đang phát và dừng lại khi tạm dừng, mô phỏng trải nghiệm nghe đĩa than thực tế.
*   **Trình điều khiển thông minh:** Hỗ trợ đầy đủ các thao tác: Phát/Tạm dừng, Chuyển bài kế tiếp/Quay lại bài trước, và cho phép tua nhạc (Seek) trực tiếp trên thanh Slider.
*   **Cá nhân hóa theo bài hát:** Mỗi bài hát trong danh sách phát sẽ có ảnh bìa (Cover art) riêng biệt. Ảnh này sẽ tự động cập nhật trên cả danh sách và trình phát chính.
*   **Hệ thống Điều hướng đa nhiệm:** Tích hợp Bottom Navigation Bar giúp người dùng chuyển đổi mượt mà giữa 4 màn hình chính:
    *   **HOME:** Trang chủ khởi đầu.
    *   **LIBRARY:** Quản lý Playlist, xem danh sách bài hát có Thumbnail và nút "Play All".
    *   **PULSE:** Màn hình phát nhạc tập trung với đĩa nhạc xoay và các nút điều khiển chính.
    *   **SETTINGS:** Cấu hình và tùy chỉnh cá nhân.
*   **Trải nghiệm không gián đoạn:** Nhạc sẽ tiếp tục phát liên tục khi bạn chuyển đổi qua lại giữa các Tab chức năng.

---

![img.png](img.png)
![img_1.png](img_1.png)

# Hướng dẫn tích hợp AudioPlayer - Giao diện Skyline Premium

Chào bạn! Dưới đây là hướng dẫn hoàn thiện để triển khai giao diện và chức năng như ý tưởng trên, sử dụng thư viện `audioplayers: ^5.2.1`.

## 1. Chuẩn bị tài nguyên (Assets)

Trong thư mục `assets/images/`, bạn đã có các ảnh: `img.png`, `img_1.png`, `img_2.png`. Hãy đảm bảo bạn đã khai báo chúng trong `pubspec.yaml`:

```yaml
dependencies:
  audioplayers: ^5.2.1

flutter:
  uses-material-design: true
  assets:
    - assets/audios/
    - assets/images/
```

## 2. Mã nguồn hoàn thiện

Mã nguồn dưới đây đã được tối ưu để xử lý xoay đĩa nhạc và thay đổi ảnh theo từng bài hát.

```dart
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const MusicPlayerApp());

class MusicPlayerApp extends StatelessWidget {
  const MusicPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F13),
        primaryColor: const Color(0xFFFF4081),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFFF4081)),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 2; // Mặc định mở tab PULSE (Now Playing)
  late AudioPlayer _audioPlayer;
  int _currentSongIndex = 0;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Cấu hình danh sách bài hát và ảnh tương ứng
  final List<Map<String, String>> _playlist = [
    {
      'title': 'Neon Skyline', 
      'artist': 'Midnight Syndicate', 
      'file': 'sample1.mp3',
      'image': 'assets/images/img.png' 
    },
    {
      'title': 'Neon Horizon', 
      'artist': 'Kavinsky', 
      'file': 'sample2.mp3',
      'image': 'assets/images/img_1.png'
    },
    {
      'title': 'Nightcall', 
      'artist': 'The Weeknd', 
      'file': 'sample3.mp3',
      'image': 'assets/images/img_2.png'
    },
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.onPlayerStateChanged.listen((s) => setState(() => _isPlaying = s == PlayerState.playing));
    _audioPlayer.onDurationChanged.listen((d) => setState(() => _duration = d));
    _audioPlayer.onPositionChanged.listen((p) => setState(() => _position = p));
    _audioPlayer.onPlayerComplete.listen((_) => _next());
  }

  void _play() async {
    await _audioPlayer.play(AssetSource(_playlist[_currentSongIndex]['file']!));
  }

  void _next() {
    setState(() => _currentSongIndex = (_currentSongIndex + 1) % _playlist.length);
    _play();
  }

  void _prev() {
    setState(() => _currentSongIndex = (_currentSongIndex - 1 + _playlist.length) % _playlist.length);
    _play();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const Center(child: Text("Home Page")),
      LibraryScreen(
        playlist: _playlist, 
        currentIndex: _currentSongIndex, 
        isPlaying: _isPlaying, 
        onSelect: (i) {
          setState(() => _currentSongIndex = i);
          _play();
        }
      ),
      PulseScreen(
        song: _playlist[_currentSongIndex],
        isPlaying: _isPlaying,
        position: _position,
        duration: _duration,
        onPlay: () => _isPlaying ? _audioPlayer.pause() : _play(),
        onNext: _next,
        onPrev: _prev,
        onSeek: (v) => _audioPlayer.seek(Duration(seconds: v.toInt())),
      ),
      const Center(child: Text("Settings Page")),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: CircleAvatar(backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3')),
        ),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0F0F13),
        selectedItemColor: const Color(0xFFFF4081),
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.library_music), label: 'LIBRARY'),
          BottomNavigationBarItem(icon: Icon(Icons.equalizer), label: 'PULSE'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'SETTINGS'),
        ],
      ),
    );
  }
}

// --- WIDGET ĐĨA NHẠC XOAY TRÒN ---
class RotatingDisc extends StatefulWidget {
  final String imageUrl;
  final bool isPlaying;

  const RotatingDisc({super.key, required this.imageUrl, required this.isPlaying});

  @override
  State<RotatingDisc> createState() => _RotatingDiscState();
}

class _RotatingDiscState extends State<RotatingDisc> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    if (!widget.isPlaying) _controller.stop();
  }

  @override
  void didUpdateWidget(RotatingDisc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Container(
        width: 260, height: 260,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white12, width: 8),
          boxShadow: [BoxShadow(color: const Color(0xFFFF4081).withOpacity(0.3), blurRadius: 40, spreadRadius: 5)],
        ),
        child: ClipOval(
          child: Image.asset(widget.imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

// --- MÀN HÌNH PULSE (NOW PLAYING) ---
class PulseScreen extends StatelessWidget {
  final Map<String, String> song;
  final bool isPlaying;
  final Duration position, duration;
  final VoidCallback onPlay, onNext, onPrev;
  final Function(double) onSeek;

  const PulseScreen({super.key, required this.song, required this.isPlaying, required this.position, required this.duration, required this.onPlay, required this.onNext, required this.onPrev, required this.onSeek});

  String _format(Duration d) => "${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        RotatingDisc(imageUrl: song['image']!, isPlaying: isPlaying),
        const SizedBox(height: 40),
        const Chip(label: Text("HIGH-RES AUDIO", style: TextStyle(fontSize: 10, color: Colors.cyan)), backgroundColor: Colors.white10),
        const SizedBox(height: 10),
        Text(song['title']!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        Text(song['artist']!, style: const TextStyle(color: Colors.grey, fontSize: 18)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(_format(position)), Text(_format(duration))],
              ),
              Slider(
                value: position.inSeconds.toDouble(),
                max: duration.inSeconds.toDouble() > 0 ? duration.inSeconds.toDouble() : 1.0,
                activeColor: const Color(0xFFFF4081),
                onChanged: onSeek,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 40, top: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Icon(Icons.shuffle, color: Colors.grey),
              IconButton(icon: const Icon(Icons.skip_previous, size: 40), onPressed: onPrev),
              GestureDetector(
                onTap: onPlay,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF4081), boxShadow: [BoxShadow(color: Color(0xFFFF4081), blurRadius: 20)]),
                  child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 40, color: Colors.white),
                ),
              ),
              IconButton(icon: const Icon(Icons.skip_next, size: 40), onPressed: onNext),
              const Icon(Icons.repeat, color: Colors.grey),
            ],
          ),
        ),
      ],
    );
  }
}

// --- MÀN HÌNH LIBRARY (PLAYLIST) ---
class LibraryScreen extends StatelessWidget {
  final List<Map<String, String>> playlist;
  final int currentIndex;
  final bool isPlaying;
  final Function(int) onSelect;

  const LibraryScreen({super.key, required this.playlist, required this.currentIndex, required this.isPlaying, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(playlist[0]['image']!, width: 120, height: 120, fit: BoxFit.cover)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("CURATED PLAYLIST", style: TextStyle(color: Colors.cyan, fontSize: 12)),
                  const Text("Midnight Drive", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => onSelect(0),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Play All"),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF4081), shape: const StadiumBorder()),
                  )
                ],
              ),
            )
          ],
        ),
        const SizedBox(height: 30),
        ...List.generate(playlist.length, (index) {
          bool isCurrent = index == currentIndex;
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(playlist[index]['image']!, width: 50, height: 50, fit: BoxFit.cover),
            ),
            title: Text(playlist[index]['title']!, style: TextStyle(color: isCurrent ? const Color(0xFFFF4081) : Colors.white)),
            subtitle: Text(playlist[index]['artist']!),
            trailing: isCurrent && isPlaying ? const Icon(Icons.graphic_eq, color: Color(0xFFFF4081)) : const Text("4:20"),
            onTap: () => onSelect(index),
          );
        }),
      ],
    );
  }
}
```

---

## 3. Cải tiến so với mã nguồn gốc

Dưới đây là các điểm đã được **nâng cấp** so với phiên bản hd.md ban đầu để khớp với giao diện trong ảnh:

### 3.1 Playlist 4 bài (thay vì 3)
Thêm bài thứ 4 `Venger - Perturbator` để khớp với danh sách hiển thị trong ảnh LIBRARY.

### 3.2 Thời gian hiển thị Remaining Time
```dart
// Cũ: hiển thị tổng thời gian
Text(_format(duration))

// Mới: hiển thị thời gian còn lại (dấu âm)
String _fmtRem() {
  final rem = _dur - _pos;
  return '-${rem.inMinutes}:${(rem.inSeconds % 60).toString().padLeft(2, '0')}';
}
```

### 3.3 Mini Player cố định
Mini Player hiển thị ở **tất cả các tab trừ PULSE**, được đặt trong `bottomNavigationBar` như một Column:
```dart
bottomNavigationBar: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (_tab != 2) _MiniPlayer(...),
    BottomNavigationBar(...),
  ],
),
```

### 3.4 Library Screen đầy đủ
- Thêm **mô tả playlist** (description text)
- Thêm nút **Heart** và **More (...)** bên cạnh Play All
- Danh sách bài có **đánh số** (1, 2, 3, 4)
- Bài đang phát: **nền hồng nhạt** + **icon equalizer** thay số thứ tự

### 3.5 AppBar Title Gradient
```dart
ShaderMask(
  shaderCallback: (b) => const LinearGradient(
    colors: [Color(0xFFFF4081), Color(0xFFFF80AB)],
  ).createShader(b),
  child: const Text('NTN MUSIC', ...),
)
```

### 3.6 Disc Glow kép (Pink + Purple)
```dart
boxShadow: [
  BoxShadow(color: _kPink.withOpacity(0.40), blurRadius: 50, spreadRadius: 8),
  BoxShadow(color: Colors.purple.withOpacity(0.25), blurRadius: 80, spreadRadius: 20),
],
```

### 3.7 Home Screen và Settings Screen
- **Home**: Hiển thị "Now Playing" card, playlist thumbnail, danh sách track gần đây
- **Settings**: Menu cài đặt với icon, title, subtitle (thay vì text trống)

### 3.8 Song Model dạng class
Thay `Map<String, String>` bằng class `Song` có typed fields để code an toàn hơn:
```dart
class Song {
  final String title, artist, file, image, displayDuration;
}
```
