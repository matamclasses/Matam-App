import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart' as iframe;
import 'package:youtube_player_flutter/youtube_player_flutter.dart' as mobile;
import 'package:url_launcher/url_launcher.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String courseId;
  final String title;
  final String videoUrl;

  const VideoPlayerScreen({
    super.key,
    required this.courseId,
    required this.title,
    required this.videoUrl,
  });

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  // â”€â”€ Platform flags â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  bool _isDesktop = false;
  bool _isMobile = false;

  // â”€â”€ Controllers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  iframe.YoutubePlayerController? _iframeController;
  mobile.YoutubePlayerController? _mobileController;

  String? _videoId;

  // â”€â”€ Watch-time tracking â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  int _watchedSeconds = 0;
  Timer? _watchTimer;

  // â”€â”€ Mobile player state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  bool _mobileEnded = false;

  // â”€â”€ Playback settings â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  double _playbackSpeed = 1.0;
  static const List<double> _speedOptions = [
    0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0
  ];

  // Robust URL extractor for mobile and web
  String? _extractVideoId(String url) {
    if (url.isEmpty) return null;
    
    // Handle youtu.be/ID?si=... format
    if (url.contains('youtu.be/')) {
      final parts = url.split('youtu.be/');
      if (parts.length > 1) {
        String idPart = parts[1];
        if (idPart.contains('?')) idPart = idPart.split('?')[0];
        if (idPart.contains('&')) idPart = idPart.split('&')[0];
        return idPart.trim();
      }
    }
    
    // Handle youtube.com/watch?v=ID format
    if (url.contains('v=')) {
      final parts = url.split('v=');
      if (parts.length > 1) {
        String idPart = parts[1];
        if (idPart.contains('&')) idPart = idPart.split('&')[0];
        return idPart.trim();
      }
    }

    // Fallback
    if (kIsWeb) {
      return iframe.YoutubePlayerController.convertUrlToId(url);
    } else {
      return mobile.YoutubePlayer.convertUrlToId(url);
    }
  }

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  @override
  void initState() {
    super.initState();

    _videoId = _extractVideoId(widget.videoUrl);

    if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      _isDesktop = true;
      _launchInBrowser();
    } else if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      _isMobile = true;
      if (_videoId != null && _videoId!.isNotEmpty) {
        _mobileController = mobile.YoutubePlayerController(
          initialVideoId: _videoId!,
          flags: const mobile.YoutubePlayerFlags(
            autoPlay: true,
            mute: false,
            loop: false,
            enableCaption: false,
            forceHD: false,
          ),
        );
        _mobileController!.addListener(_onMobilePlayerEvent);
        _watchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          _watchedSeconds++;
        });
      }
    } else {
      // Web
      if (_videoId != null && _videoId!.isNotEmpty) {
        _iframeController = iframe.YoutubePlayerController.fromVideoId(
          videoId: _videoId!,
          autoPlay: true,
          params: const iframe.YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
            mute: false,
            showVideoAnnotations: false,
            enableJavaScript: true,
            playsInline: true,
            strictRelatedVideos: true,
            enableCaption: false,
          ),
        );
        _watchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          _watchedSeconds++;
        });
      }
    }
  }

  void _onMobilePlayerEvent() {
    if (!mounted) return;
    final c = _mobileController!;
    if (c.value.playerState == mobile.PlayerState.ended) {
      setState(() => _mobileEnded = true);
    } else if (c.value.playerState == mobile.PlayerState.playing) {
      setState(() => _mobileEnded = false);
    }
  }

  Future<void> _launchInBrowser() async {
    final uri = Uri.parse(widget.videoUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _watchTimer?.cancel();
    _saveWatchTime();
    _iframeController?.close();
    _mobileController?.removeListener(_onMobilePlayerEvent);
    _mobileController?.dispose();
    // Restore portrait in case user exits while in fullscreen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _saveWatchTime() async {
    if (_watchedSeconds <= 0) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(uid)
          .update({'total_watch_seconds': FieldValue.increment(_watchedSeconds)});
    } catch (_) {}
  }

  // â”€â”€ Settings Bottom Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  void _showSettings(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: const Color(0xFF1C1C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheet) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quality
                  const Text(
                    'Quality',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const ListTile(
                      leading:
                          Icon(Icons.hd_rounded, color: Color(0xFF8B7355)),
                      title: Text('Auto (recommended)',
                          style:
                              TextStyle(color: Colors.white, fontSize: 15)),
                      subtitle: Text(
                          'YouTube selects best quality for your connection',
                          style: TextStyle(
                              color: Colors.white38, fontSize: 12)),
                      trailing: Icon(Icons.check_circle_rounded,
                          color: Color(0xFF6B4F3A), size: 20),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Playback Speed
                  const Text(
                    'Playback Speed',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _speedOptions.map((speed) {
                      final selected = speed == _playbackSpeed;
                      final label =
                          speed == 1.0 ? 'Normal' : '${speed}x';
                      return GestureDetector(
                        onTap: () {
                          _mobileController?.setPlaybackRate(speed);
                          setState(() => _playbackSpeed = speed);
                          setSheet(() {});
                          Navigator.pop(sheetCtx);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF6B4F3A)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF8B7355)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.white70,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // â”€â”€ Build â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF5F6FA);
    final titleColor = isDark ? Colors.white : const Color(0xFF1C1C2E);

    if (_isDesktop) return _buildDesktop(scaffoldBg, titleColor);
    if (_isMobile) return _buildMobile(scaffoldBg, titleColor);
    return _buildWeb();
  }

  // â”€â”€ Desktop â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildDesktop(Color scaffoldBg, Color titleColor) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back_ios_rounded, color: titleColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.title,
            style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w800,
                fontSize: 17)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _buildThumbnail(titleColor),
            ),
            const SizedBox(height: 24),
            Text(widget.title,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: titleColor)),
            const SizedBox(height: 24),
            ElevatedButton(
                onPressed: _launchInBrowser,
                child: const Text('Open in Browser')),
          ],
        ),
      ),
    );
  }

  // â”€â”€ Mobile â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildMobile(Color scaffoldBg, Color titleColor) {
    if (_mobileController == null || _videoId == null) {
      return Scaffold(
        backgroundColor: scaffoldBg,
        body: Center(
          child:
              Text('Invalid Video URL', style: TextStyle(color: titleColor)),
        ),
      );
    }

    return mobile.YoutubePlayerBuilder(
      onEnterFullScreen: () {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      },
      onExitFullScreen: () {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
      },
      player: mobile.YoutubePlayer(
        controller: _mobileController!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: const Color(0xFFFFE9B2),
        progressColors: const mobile.ProgressBarColors(
          playedColor: Color(0xFF442816),
          handleColor: Color(0xFFFFE9B2),
          bufferedColor: Colors.white24,
          backgroundColor: Colors.white10,
        ),
        onReady: () {
          _mobileController!.setVolume(100);
        },
        bottomActions: const [
          mobile.CurrentPosition(),
          mobile.ProgressBar(isExpanded: true),
          mobile.RemainingDuration(),
          mobile.FullScreenButton(),
        ],
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title:
                Text(widget.title, overflow: TextOverflow.ellipsis),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          body: Column(
            children: [
              // Player + overlays
              Stack(
                children: [
                  player,

                  // â”€â”€ Full-screen prevention logic for Long-Press and Right-Click â”€â”€
                  if (!_mobileEnded)
                    Positioned.fill(
                      child: GestureDetector(
                        onLongPress: () {},
                        onSecondaryTapDown: (_) {},
                        behavior: HitTestBehavior.translucent,
                        // Allow taps to pass through to the player underneath
                      ),
                    ),

                  // â”€â”€ Top-Right Blocker (Share / Watch Later) â”€â”€
                  if (!_mobileEnded)
                    Positioned(
                      top: 0,
                      right: 0,
                      width: 120,
                      height: 60,
                      child: GestureDetector(
                        onTap: () {},
                        onLongPress: () {},
                        onSecondaryTapDown: (_) {},
                        behavior: HitTestBehavior.opaque,
                        child: Container(color: Colors.transparent),
                      ),
                    ),

                  // â”€â”€ Branding Overlay (Bottom-Right Logo) â”€â”€
                  if (!_mobileEnded)
                    Positioned(
                      bottom: 40, // Above the progress bar
                      right: 8,
                      width: 45,
                      height: 25,
                      child: IgnorePointer(
                        ignoring: false,
                        child: GestureDetector(
                          onTap: () {},
                          onLongPress: () {},
                          onSecondaryTapDown: (_) {},
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.black26, // Even more subtle
                              borderRadius: BorderRadius.circular(4),
                            ),
                            padding: const EdgeInsets.all(2),
                            child: Opacity(
                              opacity: 0.6,
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // â”€â”€ Top-Left Blocker (Title area) â”€â”€
                  if (!_mobileEnded)
                    Positioned(
                      top: 0,
                      left: 0,
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: 60,
                      child: GestureDetector(
                        onTap: () {},
                        onLongPress: () {},
                        onSecondaryTapDown: (_) {},
                        behavior: HitTestBehavior.opaque,
                        child: Container(color: Colors.transparent),
                      ),
                    ),

                  // â”€â”€ Seek gestures overlay (Double tap & slide to seek) â”€â”€â”€â”€
                  if (!_mobileEnded)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onDoubleTapDown: (details) {
                          final screenWidth = MediaQuery.of(context).size.width;
                          final dx = details.localPosition.dx;
                          final currentPos = _mobileController!.value.position;
                          if (dx < screenWidth / 2) {
                            _mobileController!.seekTo(currentPos - const Duration(seconds: 10));
                          } else {
                            _mobileController!.seekTo(currentPos + const Duration(seconds: 10));
                          }
                        },
                        onHorizontalDragUpdate: (details) {
                          final currentPos = _mobileController!.value.position;
                          final int deltaSeconds = (details.primaryDelta ?? 0).round();
                          if (deltaSeconds != 0) {
                            _mobileController!.seekTo(currentPos + Duration(seconds: deltaSeconds * 2));
                          }
                        },
                      ),
                    ),

                  // â”€â”€ Settings gear button (top-right) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                  if (!_mobileEnded)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _SettingsButton(
                        speed: _playbackSpeed,
                        onTap: () => _showSettings(context),
                      ),
                    ),

                  // â”€â”€ End-screen blocker (hide "watch more on YouTube") â”€â”€â”€â”€â”€
                  if (_mobileEnded)
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () {
                          _mobileController!.seekTo(Duration.zero);
                          _mobileController!.play();
                          setState(() => _mobileEnded = false);
                        },
                        child: Container(
                          color: Colors.black,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF6B4F3A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.replay_rounded,
                                      color: Colors.white, size: 40),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Tap to replay',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Video info panel
              Expanded(
                child: Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'MATAM \u2022 Mathematics',
                        style: TextStyle(
                            color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // â”€â”€ Web â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildWeb() {
    if (_iframeController == null) {
      return const Scaffold(
          body: Center(child: Text('Invalid Video URL')));
    }

    return iframe.YoutubePlayerScaffold(
      controller: _iframeController!,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title:
                Text(widget.title, overflow: TextOverflow.ellipsis),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          body: Center(
            child: iframe.YoutubeValueBuilder(
              controller: _iframeController!,
              builder: (context, value) {
                final playerState = value.playerState;
                final isEnded = playerState == iframe.PlayerState.ended;
                final isPaused = playerState == iframe.PlayerState.paused;
                final showBlocker = isPaused || isEnded;

                return Stack(
                  children: [
                    player,

                    // Full-cover blocker when paused/ended
                    if (showBlocker)
                      Positioned.fill(
                        child: PointerInterceptor(
                          child: GestureDetector(
                            onTap: () {
                              if (isEnded) {
                                _iframeController!.seekTo(seconds: 0);
                              }
                              _iframeController!.playVideo();
                            },
                            child: Container(
                              color: Colors.black,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF6B4F3A),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isEnded
                                            ? Icons.replay_rounded
                                            : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      isEnded
                                          ? 'Tap to replay'
                                          : 'Tap to resume',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Full-screen right-click / long-press prevention
                    if (!showBlocker)
                      Positioned.fill(
                        child: GestureDetector(
                          onLongPress: () {},
                          onSecondaryTapDown: (_) {},
                          behavior: HitTestBehavior.translucent,
                          // Empty container allowing center taps to pass through
                        ),
                      ),

                    // Top blocker (YouTube title area & Share/Watch Later)
                    if (!showBlocker)
                      Positioned(
                        top: 0, left: 0, right: 0, height: 70,
                        child: PointerInterceptor(
                          child: GestureDetector(
                            onTap: () {},
                            onLongPress: () {},
                            onSecondaryTapDown: (_) {},
                            behavior: HitTestBehavior.opaque,
                            child: Container(color: Colors.transparent),
                          ),
                        ),
                      ),

                    // Bottom-right blocker (YouTube logo & Branding Overlay)
                    if (!showBlocker)
                      Positioned(
                        bottom: 0, right: 0,
                        width:
                            MediaQuery.of(context).size.width * 0.55,
                        height: 42,
                        child: PointerInterceptor(
                          child: GestureDetector(
                            onTap: () {},
                            onLongPress: () {},
                            onSecondaryTapDown: (_) {},
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 12, bottom: 6),
                              color: Colors.transparent, // Blocks underneath
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                padding: const EdgeInsets.all(2),
                                child: Opacity(
                                  opacity: 0.6,
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    width: 40,
                                    height: 20,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Watermark blocker
                    if (!showBlocker)
                      Positioned(
                        bottom: 42, right: 0, width: 60, height: 40,
                        child: PointerInterceptor(
                          child: GestureDetector(
                            onTap: () {},
                            onLongPress: () {},
                            onSecondaryTapDown: (_) {},
                            behavior: HitTestBehavior.opaque,
                            child: Container(color: Colors.transparent),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildThumbnail(Color titleColor) {
    final videoId =
        mobile.YoutubePlayer.convertUrlToId(widget.videoUrl);
    if (videoId == null) return const SizedBox();
    final thumb =
        'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    return Image.network(thumb,
        width: 400,
        height: 225,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.error));
  }
}

// â”€â”€ Settings gear button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _SettingsButton extends StatelessWidget {
  final double speed;
  final VoidCallback onTap;

  const _SettingsButton({required this.speed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isCustomSpeed = speed != 1.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCustomSpeed
                ? const Color(0xFF8B7355)
                : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.settings_rounded,
                color: Colors.white, size: 16),
            if (isCustomSpeed) ...[
              const SizedBox(width: 4),
              Text(
                '${speed}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
