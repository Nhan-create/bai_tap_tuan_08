import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const SimpleAudioPlayer());
}

class SimpleAudioPlayer extends StatelessWidget {
  const SimpleAudioPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Audio Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B8DEF)),
        useMaterial3: true,
      ),
      home: const AudioPlayerHome(),
    );
  }
}

class AudioPlayerHome extends StatefulWidget {
  const AudioPlayerHome({super.key});

  @override
  State<AudioPlayerHome> createState() => _AudioPlayerHomeState();
}

class _AudioPlayerHomeState extends State<AudioPlayerHome>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _audioPlayer;
  late AnimationController _rotationController;

  int _currentSongIndex = 0;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  final List<Map<String, String>> _songs = [
    {
      'path': 'audios/sample1.mp3',
      'title': 'Sample 1',
      'subtitle': 'Editorial Soundscape',
    },
    {
      'path': 'audios/sample2.mp3',
      'title': 'Sample 2',
      'subtitle': 'Editorial Soundscape',
    },
    {
      'path': 'audios/sample3.mp3',
      'title': 'Sample 3',
      'subtitle': 'Editorial Soundscape',
    },
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      final playing = state == PlayerState.playing;
      setState(() => _isPlaying = playing);
      if (playing) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    });

    _audioPlayer.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((_) => _nextSong());
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  Future<void> _playSong() async {
    await _audioPlayer.play(AssetSource(_songs[_currentSongIndex]['path']!));
  }

  Future<void> _pauseSong() async {
    await _audioPlayer.pause();
  }

  Future<void> _stopSong() async {
    await _audioPlayer.stop();
    setState(() => _position = Duration.zero);
  }

  void _nextSong() {
    setState(() {
      _currentSongIndex = (_currentSongIndex + 1) % _songs.length;
    });
    _playSong();
  }

  void _previousSong() {
    setState(() {
      _currentSongIndex =
          (_currentSongIndex - 1 + _songs.length) % _songs.length;
    });
    _playSong();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final song = _songs[_currentSongIndex];
    final maxVal =
        _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0;
    final curVal = _position.inSeconds
        .toDouble()
        .clamp(0.0, maxVal);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Icon(Icons.keyboard_arrow_down,
                      size: 28, color: Colors.black54),
                  Text(
                    'NOW PLAYING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.5,
                      color: Colors.black54,
                    ),
                  ),
                  Icon(Icons.more_horiz, size: 28, color: Colors.black54),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Rotating circular album art ──────────────
            RotationTransition(
              turns: _rotationController,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'img.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Song info ────────────────────────────────
            Text(
              song['title']!,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              song['subtitle']!,
              style: const TextStyle(fontSize: 13, color: Colors.black45),
            ),

            const SizedBox(height: 20),

            // ── Progress bar ─────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 12),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: curVal,
                      min: 0,
                      max: maxVal,
                      activeColor: const Color(0xFF5B8DEF),
                      inactiveColor: Colors.grey.shade300,
                      onChanged: (v) async {
                        await _audioPlayer
                            .seek(Duration(seconds: v.toInt()));
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_fmt(_position),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black45)),
                        Text(_fmt(_duration),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black45)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Playback controls ─────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous_rounded, size: 38),
                  color: Colors.black87,
                  onPressed: _previousSong,
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.stop_rounded, size: 34),
                  color: Colors.black87,
                  onPressed: _stopSong,
                ),
                const SizedBox(width: 4),
                Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF5B8DEF),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x445B8DEF),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        _isPlaying ? _pauseSong() : _playSong(),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.skip_next_rounded, size: 38),
                  color: Colors.black87,
                  onPressed: _nextSong,
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Extra icons row ───────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 44),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Icon(Icons.shuffle_rounded,
                      color: Colors.black38, size: 22),
                  Icon(Icons.repeat_rounded,
                      color: Colors.black38, size: 22),
                  Icon(Icons.favorite_border_rounded,
                      color: Colors.black38, size: 22),
                  Icon(Icons.volume_up_rounded,
                      color: Colors.black38, size: 22),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Song list ─────────────────────────────────
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: _songs.length,
                    separatorBuilder: (_, __) => const Divider(
                        height: 1, indent: 72, color: Color(0xFFEEEEEE)),
                    itemBuilder: (context, index) {
                      final isSelected = index == _currentSongIndex;
                      return ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF5B8DEF)
                                          .withOpacity(0.3),
                                      blurRadius: 8,
                                    )
                                  ]
                                : [],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'img.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(
                          _songs[index]['title']!,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? const Color(0xFF5B8DEF)
                                : Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          _songs[index]['subtitle']!,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black45),
                        ),
                        trailing: isSelected && _isPlaying
                            ? const Icon(Icons.graphic_eq,
                                color: Color(0xFF5B8DEF), size: 20)
                            : null,
                        onTap: () {
                          setState(() => _currentSongIndex = index);
                          _playSong();
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}