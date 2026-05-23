import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:matam/features/video/presentation/video_player_screen.dart';
import 'package:matam/features/subscription/presentation/subscription_screen.dart';

// â”€â”€ Duration helper â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Extracts YouTube video IDs from a list of video maps and sums their
/// durations using youtube_explode_dart. Returns null on error.
Future<Duration?> _fetchTotalDuration(List videos) async {
  if (videos.isEmpty) return Duration.zero;
  final yt = YoutubeExplode();
  try {
    Duration total = Duration.zero;
    for (final v in videos) {
      final url = (v as Map)['url'] ?? '';
      final id = VideoId.parseVideoId(url);
      if (id == null) continue;
      try {
        final video = await yt.videos.get(id);
        total += video.duration ?? Duration.zero;
      } catch (_) {
        // skip videos that fail to fetch
      }
    }
    return total;
  } catch (_) {
    return null;
  } finally {
    yt.close();
  }
}

String _formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h > 0) return '${h}h ${m}m';
  if (m == 0) return '<1 min';
  return '$m min';
}

// â”€â”€ Section Metadata â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SectionMeta {
  final String key;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SectionMeta({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

const List<_SectionMeta> _sections = [
  _SectionMeta(
    key: 'basics_videos',
    label: 'BASICS',
    subtitle: 'Build your foundation',
    icon: Icons.school_rounded,
    color: Color(0xFF34C988),
  ),
  _SectionMeta(
    key: 'exercise_videos',
    label: 'EXERCISE',
    subtitle: 'Practice & solve',
    icon: Icons.edit_rounded,
    color: Color(0xFF26B5C8),
  ),
];

// â”€â”€ Main Screen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class ChapterDetailScreen extends StatelessWidget {
  final String chapterId;
  final String chapterTitle;
  final String chapterDescription;
  final VoidCallback? onBack;
  final Color accentColor;
  final IconData chapterIcon;

  const ChapterDetailScreen({
    super.key,
    required this.chapterId,
    required this.chapterTitle,
    this.chapterDescription = '',
    this.onBack,
    this.accentColor = const Color(0xFF6B4F3A),
    this.chapterIcon = Icons.calculate_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF5F6FA);
    final titleColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
    final subtitleColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('profiles')
            .doc(uid)
            .snapshots(),
        builder: (ctx, profileSnap) {
          bool isPro = false;
          if (profileSnap.hasData && profileSnap.data!.exists) {
            final profileData =
                profileSnap.data!.data() as Map<String, dynamic>?;
            final sub = profileData?['subscription'] as Map<String, dynamic>?;
            isPro = sub?['status'] == 'active';
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('chapters')
                .doc(chapterId)
                .snapshots(),
            builder: (ctx, snap) {
              final data = snap.data?.data() as Map<String, dynamic>? ?? {};
              final basics = (data['basics_videos'] as List?) ?? [];
              final exercises = (data['exercise_videos'] as List?) ?? [];
              final totalVideos =
                  basics.length + exercises.length;
              final videoLists = [basics, exercises];

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // â”€â”€ AppBar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                  SliverAppBar(
                    backgroundColor: scaffoldBg,
                    elevation: 0,
                    pinned: true,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back_ios_rounded,
                          color: titleColor, size: 20),
                      onPressed: () =>
                          onBack != null ? onBack!() : Navigator.pop(context),
                    ),
                    title: Text(
                      chapterTitle,
                      style: TextStyle(
                        color: titleColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    centerTitle: true,
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 30),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // â”€â”€ Hero Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                        _HeroCard(
                          title: chapterTitle,
                          description: chapterDescription.isNotEmpty
                              ? chapterDescription
                              : 'Master this chapter step by step',
                          icon: chapterIcon,
                          accentColor: accentColor,
                        ),
                        const SizedBox(height: 28),

                        // â”€â”€ Learning Path Header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                        Text(
                          'Learning Path',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Complete each step to master this chapter',
                          style: TextStyle(fontSize: 13, color: subtitleColor),
                        ),
                        const SizedBox(height: 20),

                        // â”€â”€ Loading / Empty / Steps â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                        if (snap.connectionState == ConnectionState.waiting)
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Center(
                                child: CircularProgressIndicator(
                                    color: accentColor)),
                          )
                        else if (totalVideos == 0)
                          _buildEmptyState(context)
                        else
                          for (int i = 0; i < _sections.length; i++) ...[
                            Builder(builder: (ctx) {
                              final isBasics =
                                  _sections[i].key == 'basics_videos';
                              final isLocked = !isBasics && !isPro;
                              return _StepCard(
                                stepNumber: i + 1,
                                meta: _sections[i],
                                chapterId: chapterId,
                                chapterTitle: chapterTitle,
                                isLast: i == _sections.length - 1,
                                videos: videoLists[i],
                                isLocked: isLocked,
                                onTap: () {
                                  if (isLocked) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const SubscriptionScreen()),
                                    );
                                  }
                                },
                              );
                            }),
                          ],

                        const SizedBox(height: 28),

                        // â”€â”€ Take Chapter Test â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                        _TakeTestButton(accentColor: accentColor, isPro: isPro),
                        const SizedBox(height: 16),
                      ]),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: isDark
                ? accentColor.withOpacity(0.15)
                : accentColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child:
              Icon(Icons.video_library_rounded, size: 42, color: accentColor),
        ),
        const SizedBox(height: 20),
        Text(
          'No Videos Yet',
          style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF1C1C2E)),
        ),
        const SizedBox(height: 8),
        Text(
          'Videos uploaded by your teacher\nwill appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
              height: 1.6,
              fontSize: 14),
        ),
      ]),
    );
  }
}

// â”€â”€ Hero Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _HeroCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;

  const _HeroCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color lighter = Color.lerp(accentColor, Colors.white, 0.30)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor, lighter],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: 0,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '0% complete',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Step Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StepCard extends StatefulWidget {
  final int stepNumber;
  final _SectionMeta meta;
  final String chapterId;
  final String chapterTitle;
  final bool isLast;
  final List videos;
  final VoidCallback? onTap;
  final bool isLocked;

  const _StepCard({
    super.key,
    required this.stepNumber,
    required this.meta,
    required this.chapterId,
    required this.chapterTitle,
    required this.isLast,
    required this.videos,
    this.onTap,
    this.isLocked = false,
  });

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  Future<Duration?>? _durationFuture;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.videos.isNotEmpty) {
      _durationFuture = _fetchTotalDuration(widget.videos);
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0] + s.substring(1).toLowerCase();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF1C2333) : const Color(0xFFEEEEF2);
    final titleColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
    final subtitleColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final lineColor =
        isDark ? const Color(0xFF2D3748) : const Color(0xFFDEDEE8);

    final isAvailable = widget.videos.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // â”€â”€ Number circle + vertical connector â”€â”€
        SizedBox(
          width: 40,
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAvailable
                      ? widget.meta.color.withOpacity(0.15)
                      : (isDark
                          ? const Color(0xFF1C2333)
                          : const Color(0xFFF0F0F5)),
                  border: Border.all(
                    color: isAvailable ? widget.meta.color : lineColor,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${widget.stepNumber}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isAvailable ? widget.meta.color : subtitleColor,
                    ),
                  ),
                ),
              ),
              if (!widget.isLast)
                Container(
                  width: 2,
                  height: 46,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // â”€â”€ Main Card â”€â”€
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: () {
                if (widget.isLocked && widget.onTap != null) {
                  widget.onTap!();
                } else if (widget.videos.isNotEmpty) {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                }
              },
              child: Container(
                margin: EdgeInsets.only(
                    bottom: (_isExpanded || widget.isLast) ? 0 : 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.2)
                          : Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Section icon badge
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: widget.meta.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(widget.meta.icon,
                          color: widget.meta.color, size: 18),
                    ),
                    const SizedBox(width: 12),

                    // Text section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Label row + duration
                          Row(
                            children: [
                              Text(
                                widget.meta.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: widget.meta.color,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const Spacer(),
                              // â”€â”€ Real duration â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                              if (_durationFuture != null)
                                FutureBuilder<Duration?>(
                                  future: _durationFuture,
                                  builder: (ctx, snap) {
                                    final text = snap.connectionState ==
                                            ConnectionState.done
                                        ? (snap.data != null
                                            ? _formatDuration(snap.data!)
                                            : '${widget.videos.length} videos')
                                        : '...';
                                    return Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (snap.connectionState !=
                                            ConnectionState.done)
                                          SizedBox(
                                            width: 10,
                                            height: 10,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1.5,
                                              color: widget.meta.color,
                                            ),
                                          ),
                                        if (snap.connectionState !=
                                            ConnectionState.done)
                                          const SizedBox(width: 4),
                                        Text(
                                          text,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: subtitleColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              else
                                Text(
                                  '${widget.videos.length} videos',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: subtitleColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),

                          // Title
                          Text(
                            '${widget.chapterTitle} - ${_capitalize(widget.meta.label)}s',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isAvailable ? titleColor : subtitleColor,
                            ),
                          ),
                          const SizedBox(height: 2),

                          // Subtitle + video count chip
                          Row(
                            children: [
                              Text(
                                widget.isLocked
                                    ? 'Pro required to unlock'
                                    : widget.meta.subtitle,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: widget.isLocked
                                        ? Colors.orange
                                        : subtitleColor,
                                    fontWeight: widget.isLocked
                                        ? FontWeight.w600
                                        : FontWeight.normal),
                              ),
                              const SizedBox(width: 8),
                              if (isAvailable && !widget.isLocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: widget.meta.color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${widget.videos.length} video${widget.videos.length != 1 ? "s" : ""}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: widget.meta.color,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Play circle button / Lock icon
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.isLocked
                              ? Colors.orange
                              : (isAvailable ? widget.meta.color : lineColor),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        widget.isLocked
                            ? Icons.lock_rounded
                            : Icons.play_arrow_rounded,
                        color: widget.isLocked
                            ? Colors.orange
                            : (isAvailable ? widget.meta.color : lineColor),
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded && isAvailable && !widget.isLocked)
              Container(
                margin: EdgeInsets.only(top: 8, bottom: widget.isLast ? 0 : 12),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(widget.videos.length, (i) {
                    final v = widget.videos[i];
                    final url = v['url'] ?? '';
                    final originalTitle = v['title'] ?? 'Video ${i + 1}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _playVideo(context, originalTitle, url),
                          borderRadius: BorderRadius.circular(16),
                          splashColor: widget.meta.color.withOpacity(0.1),
                          highlightColor: widget.meta.color.withOpacity(0.05),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? widget.meta.color.withOpacity(0.06)
                                  : widget.meta.color.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: widget.meta.color.withOpacity(0.25),
                                  width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.meta.color.withOpacity(0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: widget.meta.color.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color:
                                            widget.meta.color.withOpacity(0.3),
                                        width: 1),
                                  ),
                                  child: Icon(Icons.play_arrow_rounded,
                                      color: widget.meta.color, size: 28),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.meta.key == 'exercise_videos'
                                            ? 'Exercise ${i + 1}'
                                            : 'Basics ${i + 1}',
                                        style: TextStyle(
                                          color: widget.meta.color,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        originalTitle,
                                        style: TextStyle(
                                          color: titleColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.black.withOpacity(0.03),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.chevron_right_rounded,
                                      color: subtitleColor, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
          ]),
        ),
      ],
    );
  }

  Future<void> _playVideo(
      BuildContext context, String title, String url) async {
    debugPrint('=== playing video $title, url: $url');
    if (url.isEmpty) {
      debugPrint('=== URL IS EMPTY');
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      // Track this video as watched (for progress calculation)
      FirebaseFirestore.instance.collection('profiles').doc(uid).set({
        'watched_video_urls': FieldValue.arrayUnion([url]),
        'last_watched': {
          'chapter_context': widget.chapterTitle,
          'chapter_id': widget.chapterId,
          'video_title': title,
          'video_url': url,
          'timestamp': FieldValue.serverTimestamp(),
        }
      }, SetOptions(merge: true)).catchError((e) {
        debugPrint('Failed to save last watched: $e');
      });
    }

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(
            courseId: widget.chapterId,
            title: title,
            videoUrl: url,
          ),
        ),
      );
    }
  }
}

// â”€â”€ Take Test Button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TakeTestButton extends StatelessWidget {
  final Color accentColor;
  final bool isPro;
  const _TakeTestButton({required this.accentColor, required this.isPro});

  @override
  Widget build(BuildContext context) {
    final Color lighter = Color.lerp(accentColor, Colors.white, 0.30)!;

    return GestureDetector(
      onTap: () {
        if (!isPro) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
          );
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chapter test coming soon!')),
        );
      },
      child: Container(
        width: double.infinity,
        height: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [accentColor, lighter],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.article_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Take Chapter Test',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '10 questions',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 22),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}
