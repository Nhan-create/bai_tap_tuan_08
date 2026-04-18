import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(const VideoRecorderApp());
}

class VideoRecorderApp extends StatelessWidget {
  const VideoRecorderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Recorder & Playback',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: const VideoRecorderHome(),
    );
  }
}

class VideoRecorderHome extends StatefulWidget {
  const VideoRecorderHome({super.key});

  @override
  State<VideoRecorderHome> createState() => _VideoRecorderHomeState();
}

class _VideoRecorderHomeState extends State<VideoRecorderHome> {
  VideoPlayerController? _controller;
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  bool _hasError = false;
  bool _isEnded = false;
  bool _isFullscreen = false;
  double _playbackSpeed = 1.0;

  final List<double> _speedOptions = [0.5, 1.0, 1.5, 2.0];

  @override
  void dispose() {
    _controller?.dispose();
    _exitFullscreen();
    super.dispose();
  }

  Future<void> _requestPermission(Permission permission) async {
    if (await permission.isDenied) {
      await permission.request();
    }
  }

  Future<void> _pickVideoFromGallery() async {
    await _requestPermission(Permission.photos);
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) await _loadVideo(File(file.path));
  }

  Future<void> _recordVideoFromCamera() async {
    await _requestPermission(Permission.camera);
    await _requestPermission(Permission.microphone);
    final XFile? file = await _picker.pickVideo(source: ImageSource.camera);
    if (file != null) await _loadVideo(File(file.path));
  }

  Future<void> _loadVideo(File videoFile) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _isEnded = false;
    });

    _controller?.dispose();
    final controller = VideoPlayerController.file(videoFile);

    try {
      await controller.initialize();
      controller.addListener(_onVideoListener);
      await controller.setPlaybackSpeed(_playbackSpeed);
      await controller.play();
      setState(() {
        _controller = controller;
        _isLoading = false;
      });
    } catch (_) {
      controller.dispose();
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _onVideoListener() {
    if (_controller == null) return;
    final pos = _controller!.value.position;
    final dur = _controller!.value.duration;
    if (dur.inSeconds > 0 && pos >= dur && !_isEnded) {
      setState(() => _isEnded = true);
    }
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    setState(() {
      _isEnded = false;
      _controller!.value.isPlaying
          ? _controller!.pause()
          : _controller!.play();
    });
  }

  void _replay() {
    if (_controller == null) return;
    setState(() => _isEnded = false);
    _controller!.seekTo(Duration.zero);
    _controller!.play();
  }

  void _toggleMute() {
    if (_controller == null) return;
    setState(() {
      _controller!.value.volume > 0
          ? _controller!.setVolume(0)
          : _controller!.setVolume(1);
    });
  }

  Future<void> _setSpeed(double speed) async {
    setState(() => _playbackSpeed = speed);
    await _controller?.setPlaybackSpeed(speed);
  }

  void _toggleFullscreen() {
    if (_isFullscreen) {
      _exitFullscreen();
    } else {
      _enterFullscreen();
    }
  }

  void _enterFullscreen() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    setState(() => _isFullscreen = true);
  }

  void _exitFullscreen() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() => _isFullscreen = false);
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildVideoArea() {
    if (_isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_hasError) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 48),
              SizedBox(height: 8),
              Text('Không thể tải video. Vui lòng thử lại.',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    if (_controller == null || !_controller!.value.isInitialized) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.videocam_off, size: 48,
                  color: Colors.grey.shade400),
              const SizedBox(height: 8),
              const Text('Chưa có video nào được chọn.'),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _togglePlayPause,
      child: AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller!),
            if (_isEnded)
              Container(
                color: Colors.black45,
                child: const Icon(Icons.replay,
                    color: Colors.white, size: 64),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    final isMuted = _controller!.value.volume == 0;

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _controller!,
      builder: (context, value, child) {
        final pos = value.position;
        final dur = value.duration;
        final progress =
            dur.inMilliseconds > 0 ? pos.inMilliseconds / dur.inMilliseconds : 0.0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Slider(
                value: progress.clamp(0.0, 1.0),
                onChanged: (v) {
                  final newPos = Duration(
                    milliseconds: (v * dur.inMilliseconds).round(),
                  );
                  _controller!.seekTo(newPos);
                  setState(() => _isEnded = false);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(pos),
                        style: const TextStyle(fontSize: 12)),
                    Text(_formatDuration(dur),
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
                    onPressed: _toggleMute,
                    tooltip: isMuted ? 'Bật âm' : 'Tắt âm',
                  ),
                  _isEnded
                      ? IconButton(
                          icon: const Icon(Icons.replay, size: 32),
                          onPressed: _replay,
                          tooltip: 'Xem lại',
                        )
                      : IconButton(
                          icon: Icon(
                            value.isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 32,
                          ),
                          onPressed: _togglePlayPause,
                          tooltip: value.isPlaying ? 'Tạm dừng' : 'Phát',
                        ),
                  PopupMenuButton<double>(
                    icon: Text('${_playbackSpeed}x',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    tooltip: 'Tốc độ phát',
                    onSelected: _setSpeed,
                    itemBuilder: (_) => _speedOptions
                        .map((s) => PopupMenuItem(
                              value: s,
                              child: Text('${s}x'),
                            ))
                        .toList(),
                  ),
                  IconButton(
                    icon: Icon(_isFullscreen
                        ? Icons.fullscreen_exit
                        : Icons.fullscreen),
                    onPressed: _toggleFullscreen,
                    tooltip: _isFullscreen ? 'Thoát toàn màn hình' : 'Toàn màn hình',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isFullscreen
          ? null
          : AppBar(
              title: const Text('Video Recorder & Playback'),
              backgroundColor:
                  Theme.of(context).colorScheme.inversePrimary,
            ),
      backgroundColor: _isFullscreen ? Colors.black : null,
      body: _isFullscreen
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildVideoArea(),
                _buildControls(),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildVideoArea(),
                  const SizedBox(height: 8),
                  _buildControls(),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _pickVideoFromGallery,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Chọn video từ Gallery'),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _recordVideoFromCamera,
                          icon: const Icon(Icons.videocam),
                          label: const Text('Quay video từ Camera'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}