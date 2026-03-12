import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mind_ease_ui/screens/mood_tracker_screen.dart';
import 'package:mind_ease_ui/services/mood_service.dart';
import 'package:mind_ease_ui/services/music_recommendation_service.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  static const _userGrad = LinearGradient(
    colors: [Color(0xFF00C2A8), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _aiGrad = LinearGradient(
    colors: [Color(0xFF4A66FF), Color(0xFF9C27B0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  final AudioPlayer _player = AudioPlayer();

  bool _loading = true;
  String? _error;

  int? _todayMood;
  List<Map<String, dynamic>> _tracks = [];

  String? _playingUrl;
  int? _playingIndex;

  PlayerState _state = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();

    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _state = PlayerState.stopped;
        _playingUrl = null;
        _playingIndex = null;
        _duration = Duration.zero;
        _position = Duration.zero;
      });
    });

    _player.onDurationChanged.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d);
    });

    _player.onPositionChanged.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    });

    _player.onPlayerStateChanged.listen((s) {
      if (!mounted) return;
      setState(() => _state = s);
    });

    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _moodLabel(int mood) {
    switch (mood) {
      case 1:
        return "😞 Lagi berat";
      case 2:
        return "😕 Kurang oke";
      case 3:
        return "😐 Netral";
      case 4:
        return "🙂 Lumayan";
      case 5:
        return "😄 Senang";
      default:
        return "Mood";
    }
  }

  Widget _glass({required Widget child, double radius = 18}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: child,
        ),
      ),
    );
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final mood = await MoodService.getTodayMood();
      _todayMood = mood;

      if (mood == null) {
        setState(() {
          _tracks = [];
          _loading = false;
        });
        return;
      }

      final tracks =
          await MusicRecommendationService.recommend(mood: mood, limit: 14);

      setState(() {
        _tracks = tracks;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _playTrack(int index) async {
    final preview = _tracks[index]['preview_url']?.toString();
    if (preview == null || preview.isEmpty) return;

    await _player.stop();
    await _player.play(UrlSource(preview));

    setState(() {
      _playingUrl = preview;
      _playingIndex = index;
      _position = Duration.zero;
      _duration = Duration.zero;
    });
  }

  Future<void> _togglePlay(int index) async {
    final preview = _tracks[index]['preview_url']?.toString();
    if (preview == null || preview.isEmpty) return;

    final isSame = _playingUrl == preview;

    // kalau klik item yang sedang aktif -> pause/resume/stop
    if (isSame) {
      if (_state == PlayerState.playing) {
        await _player.pause();
      } else if (_state == PlayerState.paused) {
        await _player.resume();
      } else {
        await _playTrack(index);
      }
      return;
    }

    // kalau track baru
    await _playTrack(index);
  }

  Future<void> _stop() async {
    await _player.stop();
    if (!mounted) return;
    setState(() {
      _playingUrl = null;
      _playingIndex = null;
      _position = Duration.zero;
      _duration = Duration.zero;
      _state = PlayerState.stopped;
    });
  }

  String _fmt(Duration d) {
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final canBack = Navigator.canPop(context);
    final showMiniPlayer = _playingIndex != null && _playingIndex! < _tracks.length;

    final bottomPadding = showMiniPlayer ? 120.0 : 14.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          titleSpacing: 12,
          leading: canBack
              ? Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _glass(
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                )
              : null,
          title: _glass(
            radius: 18,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.music_note_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Music For You',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _glass(
                radius: 18,
                child: IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _load,
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/music.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: const Color(0xFF06121A).withOpacity(0.78),
              ),
            ),

            SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(14, 68, 14, bottomPadding),
                children: [
                  // Mood header
                  _glass(
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: _userGrad,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: const Icon(Icons.waves_rounded,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _todayMood == null
                                  ? 'Belum ada mood hari ini.\nTrack mood dulu biar aku rekomendasiin musiknya.'
                                  : 'Rekomendasi berdasarkan mood hari ini: ${_moodLabel(_todayMood!)}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                  else if (_error != null)
                    _glass(
                      radius: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _error!,
                          style:
                              TextStyle(color: Colors.white.withOpacity(0.9)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else if (_todayMood == null)
                    _glass(
                      radius: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              'absen mood duls yak biar aku kasi rekom music yang mantep',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: _aiGrad,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const MoodTrackerScreen()),
                                  ).then((_) => _load());
                                },
                                child: const Text(
                                  'Track Mood',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_tracks.isEmpty)
                    _glass(
                      radius: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Rekomendasi belum tersedia.\nCoba refresh ya.',
                          style:
                              TextStyle(color: Colors.white.withOpacity(0.9)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...List.generate(_tracks.length, (i) {
                      final t = _tracks[i];
                      final title = (t['name'] ?? '').toString();
                      final artists = (t['artists'] ?? '').toString();
                      final img = t['image']?.toString();
                      final preview = t['preview_url']?.toString();

                      final isActive =
                          preview != null && preview.isNotEmpty && _playingUrl == preview;
                      final isPlaying = isActive && _state == PlayerState.playing;
                      final isPaused = isActive && _state == PlayerState.paused;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _glass(
                          radius: 20,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: (img != null && img.isNotEmpty)
                                  ? Image.network(
                                      img,
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _fallbackCover(),
                                    )
                                  : _fallbackCover(),
                            ),
                            title: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              artists,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7)),
                            ),
                            trailing: Container(
                              decoration: BoxDecoration(
                                gradient: isActive ? _aiGrad : _userGrad,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: IconButton(
                                icon: Icon(
                                  isPlaying
                                      ? Icons.pause_rounded
                                      : isPaused
                                          ? Icons.play_arrow_rounded
                                          : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: (preview == null || preview.isEmpty)
                                    ? null
                                    : () => _togglePlay(i),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),

            // MINI PLAYER BAR
            if (showMiniPlayer) _buildMiniPlayer(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPlayer(BuildContext context) {
    final i = _playingIndex!;
    final t = _tracks[i];
    final title = (t['name'] ?? '').toString();
    final artists = (t['artists'] ?? '').toString();
    final img = t['image']?.toString();

    final isPlaying = _state == PlayerState.playing;
    final isPaused = _state == PlayerState.paused;

    final dur = _duration.inMilliseconds == 0 ? const Duration(seconds: 30) : _duration;
    final pos = _position > dur ? dur : _position;

    final sliderMax = dur.inMilliseconds.toDouble().clamp(1.0, 30000.0);
    final sliderVal = pos.inMilliseconds.toDouble().clamp(0.0, sliderMax);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: _glass(
          radius: 22,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: (img != null && img.isNotEmpty)
                          ? Image.network(
                              img,
                              width: 46,
                              height: 46,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _fallbackCoverSmall(),
                            )
                          : _fallbackCoverSmall(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            artists,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.70),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: _aiGrad,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        icon: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : isPaused
                                  ? Icons.play_arrow_rounded
                                  : Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          if (isPlaying) {
                            await _player.pause();
                          } else if (isPaused) {
                            await _player.resume();
                          } else {
                            // fallback
                            await _togglePlay(i);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: _userGrad,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.stop_rounded, color: Colors.white),
                        onPressed: _stop,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Text(
                      _fmt(pos),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                        ),
                        child: Slider(
                          min: 0,
                          max: sliderMax,
                          value: sliderVal,
                          activeColor: const Color(0xFF00E676),
                          inactiveColor: Colors.white.withOpacity(0.18),
                          onChanged: (v) async {
                            // seek
                            final to = Duration(milliseconds: v.toInt());
                            await _player.seek(to);
                          },
                        ),
                      ),
                    ),
                    Text(
                      _fmt(dur),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallbackCover() {
    return Container(
      width: 54,
      height: 54,
      color: Colors.white.withOpacity(0.12),
      child: const Icon(Icons.music_note_rounded, color: Colors.white70),
    );
  }

  Widget _fallbackCoverSmall() {
    return Container(
      width: 46,
      height: 46,
      color: Colors.white.withOpacity(0.12),
      child: const Icon(Icons.music_note_rounded, color: Colors.white70),
    );
  }
}