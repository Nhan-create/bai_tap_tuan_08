import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const MusicPlayerApp());

const _kPink = Color(0xFFFF4081);
const _kDark = Color(0xFF0F0F13);
const _kCard = Color(0xFF1A1A22);

class Song {
  final String title, artist, file, image, displayDuration;
  const Song({
    required this.title,
    required this.artist,
    required this.file,
    required this.image,
    required this.displayDuration,
  });
}

const _playlist = [
  Song(title: 'Neon Horizon', artist: 'Kavinsky, The Weeknd', file: 'audios/sample1.mp3', image: 'assets/images/img_1.png', displayDuration: '4:12'),
  Song(title: 'Nightcall', artist: 'Kavinsky', file: 'audios/sample2.mp3', image: 'assets/images/img.png', displayDuration: '4:18'),
  Song(title: 'Resonance', artist: 'HOME', file: 'audios/sample3.mp3', image: 'assets/images/img_2.png', displayDuration: '3:32'),
  Song(title: 'Venger', artist: 'Perturbator', file: 'audios/sample1.mp3', image: 'assets/images/img.png', displayDuration: '5:08'),
];

class MusicPlayerApp extends StatelessWidget {
  const MusicPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: _kDark,
        primaryColor: _kPink,
        colorScheme: const ColorScheme.dark(primary: _kPink),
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
  int _tab = 2;
  int _songIdx = 0;
  bool _playing = false;
  Duration _dur = Duration.zero;
  Duration _pos = Duration.zero;
  late AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playing = s == PlayerState.playing);
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _dur = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _pos = p);
    });
    _player.onPlayerComplete.listen((_) => _next());
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _play() => _player.play(AssetSource(_playlist[_songIdx].file));
  void _toggle() => _playing ? _player.pause() : _play();
  void _next() {
    setState(() => _songIdx = (_songIdx + 1) % _playlist.length);
    _play();
  }

  void _prev() {
    setState(() => _songIdx = (_songIdx - 1 + _playlist.length) % _playlist.length);
    _play();
  }

  void _select(int i) {
    setState(() => _songIdx = i);
    _play();
  }

  String _fmtPos() {
    final m = _pos.inMinutes;
    final s = (_pos.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _fmtRem() {
    if (_dur == Duration.zero) return '-0:00';
    final rem = _dur - _pos;
    final m = rem.inMinutes;
    final s = (rem.inSeconds % 60).toString().padLeft(2, '0');
    return '-$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final song = _playlist[_songIdx];
    final pages = [
      _HomeScreen(
        playlist: _playlist,
        currentSong: song,
        isPlaying: _playing,
        onGoToPulse: () => setState(() => _tab = 2),
        onGoToLibrary: () => setState(() => _tab = 1),
      ),
      _LibraryScreen(
        playlist: _playlist,
        currentIdx: _songIdx,
        isPlaying: _playing,
        onSelect: _select,
      ),
      _PulseScreen(
        song: song,
        isPlaying: _playing,
        pos: _pos,
        dur: _dur,
        posText: _fmtPos(),
        remText: _fmtRem(),
        onPlay: _toggle,
        onNext: _next,
        onPrev: _prev,
        onSeek: (v) => _player.seek(Duration(seconds: v.toInt())),
      ),
      const _SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: _kDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3'),
          ),
        ),
        centerTitle: true,
        title: ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [Color(0xFFFF4081), Color(0xFFFF80AB)],
          ).createShader(b),
          child: const Text(
            'NTN MUSIC',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: pages[_tab],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_tab != 2)
            _MiniPlayer(
              song: song,
              isPlaying: _playing,
              onToggle: _toggle,
              onNext: _next,
              onPrev: _prev,
            ),
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: _kDark,
            selectedItemColor: _kPink,
            unselectedItemColor: Colors.grey,
            currentIndex: _tab,
            onTap: (i) => setState(() => _tab = i),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'HOME'),
              BottomNavigationBarItem(icon: Icon(Icons.library_music), label: 'LIBRARY'),
              BottomNavigationBarItem(icon: Icon(Icons.equalizer), label: 'PULSE'),
              BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'SETTINGS'),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── ROTATING DISC ────────────────────────────────────────────────────────────

class _RotatingDisc extends StatefulWidget {
  final String image;
  final bool isPlaying;
  const _RotatingDisc({required this.image, required this.isPlaying});

  @override
  State<_RotatingDisc> createState() => _RotatingDiscState();
}

class _RotatingDiscState extends State<_RotatingDisc>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 20));
    if (widget.isPlaying) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(_RotatingDisc old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.isPlaying && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: _kPink.withValues(alpha: 0.40),
              blurRadius: 50,
              spreadRadius: 8),
          BoxShadow(
              color: Colors.purple.withValues(alpha: 0.25),
              blurRadius: 80,
              spreadRadius: 20),
        ],
      ),
      child: RotationTransition(
        turns: _ctrl,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24, width: 6),
          ),
          child: ClipOval(
            child: Image.asset(widget.image, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

// ─── PULSE SCREEN ─────────────────────────────────────────────────────────────

class _PulseScreen extends StatelessWidget {
  final Song song;
  final bool isPlaying;
  final Duration pos, dur;
  final String posText, remText;
  final VoidCallback onPlay, onNext, onPrev;
  final Function(double) onSeek;

  const _PulseScreen({
    required this.song,
    required this.isPlaying,
    required this.pos,
    required this.dur,
    required this.posText,
    required this.remText,
    required this.onPlay,
    required this.onNext,
    required this.onPrev,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal =
        dur.inSeconds.toDouble() > 0 ? dur.inSeconds.toDouble() : 1.0;
    final curVal = pos.inSeconds.toDouble().clamp(0.0, maxVal);

    return Column(
      children: [
        const SizedBox(height: 20),
        _RotatingDisc(image: song.image, isPlaying: isPlaying),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'HIGH-RES AUDIO',
            style: TextStyle(
                fontSize: 11, color: Colors.cyan, letterSpacing: 1.5),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          song.title,
          style: const TextStyle(
              fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(song.artist,
            style: const TextStyle(color: Colors.grey, fontSize: 16)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(posText,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 13)),
                  Text(remText,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 13)),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: _kPink,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: _kPink,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayColor: _kPink.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: curVal,
                  max: maxVal,
                  onChanged: onSeek,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 36, top: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Icon(Icons.shuffle, color: Colors.grey, size: 22),
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 38),
                color: Colors.white,
                onPressed: onPrev,
              ),
              GestureDetector(
                onTap: onPlay,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kPink,
                    boxShadow: [
                      BoxShadow(
                          color: _kPink.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 2),
                    ],
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, size: 38),
                color: Colors.white,
                onPressed: onNext,
              ),
              const Icon(Icons.repeat, color: Colors.grey, size: 22),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── LIBRARY SCREEN ───────────────────────────────────────────────────────────

class _LibraryScreen extends StatelessWidget {
  final List<Song> playlist;
  final int currentIdx;
  final bool isPlaying;
  final Function(int) onSelect;

  const _LibraryScreen({
    required this.playlist,
    required this.currentIdx,
    required this.isPlaying,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/img_1.png',
              width: 180,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'CURATED PLAYLIST',
          style: TextStyle(
              color: Colors.cyan, fontSize: 12, letterSpacing: 1.5),
        ),
        const SizedBox(height: 8),
        const Text(
          'Midnight Drive',
          style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        const SizedBox(height: 8),
        const Text(
          'A continuous mix of dark synthwave, driving basslines, and ethereal vocals for the nocturnal journey.',
          style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => onSelect(0),
              icon: const Icon(Icons.play_arrow, size: 20),
              label: const Text('Play All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPink,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
              ),
            ),
            const SizedBox(width: 12),
            _IconBtn(icon: Icons.favorite_border),
            const SizedBox(width: 10),
            _IconBtn(icon: Icons.more_horiz),
          ],
        ),
        const SizedBox(height: 24),
        ...List.generate(playlist.length, (i) {
          final song = playlist[i];
          final isCurrent = i == currentIdx;
          return Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: isCurrent
                  ? _kPink.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    child: isCurrent
                        ? const Icon(Icons.equalizer,
                            color: _kPink, size: 20)
                        : Text(
                            '${i + 1}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14),
                          ),
                  ),
                  const SizedBox(width: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(song.image,
                        width: 48, height: 48, fit: BoxFit.cover),
                  ),
                ],
              ),
              title: Text(
                song.title,
                style: TextStyle(
                  color: isCurrent ? _kPink : Colors.white,
                  fontWeight: isCurrent
                      ? FontWeight.bold
                      : FontWeight.normal,
                  fontSize: 15,
                ),
              ),
              subtitle: Text(
                song.artist,
                style:
                    const TextStyle(color: Colors.grey, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                song.displayDuration,
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 13),
              ),
              onTap: () => onSelect(i),
            ),
          );
        }),
      ],
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  const _IconBtn({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration:
          const BoxDecoration(color: _kCard, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

// ─── MINI PLAYER ──────────────────────────────────────────────────────────────

class _MiniPlayer extends StatelessWidget {
  final Song song;
  final bool isPlaying;
  final VoidCallback onToggle, onNext, onPrev;

  const _MiniPlayer({
    required this.song,
    required this.isPlaying,
    required this.onToggle,
    required this.onNext,
    required this.onPrev,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: _kCard,
        border:
            Border(top: BorderSide(color: Colors.white12, width: 0.5)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(song.image,
                width: 44, height: 44, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  song.artist,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.skip_previous),
            color: Colors.white,
            onPressed: onPrev,
          ),
          Container(
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: _kPink),
            child: IconButton(
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              color: Colors.white,
              iconSize: 24,
              onPressed: onToggle,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            color: Colors.white,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────

class _HomeScreen extends StatelessWidget {
  final List<Song> playlist;
  final Song currentSong;
  final bool isPlaying;
  final VoidCallback onGoToPulse, onGoToLibrary;

  const _HomeScreen({
    required this.playlist,
    required this.currentSong,
    required this.isPlaying,
    required this.onGoToPulse,
    required this.onGoToLibrary,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Good Evening,',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          const Text(
            'Neon Rider',
            style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: onGoToPulse,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D1B2E), Color(0xFF1A0E1E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: _kPink.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(currentSong.image,
                        width: 70, height: 70, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NOW PLAYING',
                            style: TextStyle(
                                color: Colors.cyan,
                                fontSize: 11,
                                letterSpacing: 1.5)),
                        const SizedBox(height: 4),
                        Text(
                          currentSong.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        Text(currentSong.artist,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_circle_fill,
                      color: _kPink, size: 36),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Playlists',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              TextButton(
                  onPressed: onGoToLibrary,
                  child: const Text('See All',
                      style: TextStyle(color: _kPink))),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onGoToLibrary,
            child: Container(
              width: 160,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _kCard),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12)),
                    child: Image.asset('assets/images/img_1.png',
                        height: 160, width: 160, fit: BoxFit.cover),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Midnight Drive',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('4 songs',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Tracks',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(playlist.length > 3 ? 3 : playlist.length,
              (i) {
            final song = playlist[i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(song.image,
                    width: 48, height: 48, fit: BoxFit.cover),
              ),
              title: Text(song.title,
                  style: const TextStyle(color: Colors.white)),
              subtitle: Text(song.artist,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12)),
              trailing: Text(song.displayDuration,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13)),
            );
          }),
        ],
      ),
    );
  }
}

// ─── SETTINGS SCREEN ──────────────────────────────────────────────────────────

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Settings',
            style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _buildTile(Icons.person, 'Profile', 'Manage your account'),
        _buildTile(
            Icons.notifications, 'Notifications', 'Configure alerts'),
        _buildTile(Icons.color_lens, 'Appearance', 'Neon Synthwave theme'),
        _buildTile(
            Icons.audio_file, 'Audio Quality', 'High-res 320kbps'),
        _buildTile(Icons.info_outline, 'About', 'NTN Music v1.0.0'),
      ],
    );
  }

  Widget _buildTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _kPink.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _kPink, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}