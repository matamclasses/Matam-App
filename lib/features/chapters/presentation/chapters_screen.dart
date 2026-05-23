import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chapter_detail_screen.dart';

class ChaptersScreen extends StatefulWidget {
  final String? subject;
  final VoidCallback? onBack;
  final void Function(String courseId, String courseTitle, String desc,
      IconData icon, Color accent)? onOpenChapter;

  const ChaptersScreen({Key? key, this.subject, this.onBack, this.onOpenChapter})
      : super(key: key);

  @override
  _ChaptersScreenState createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  String? _classLevel;
  List<String> _watchedUrls = [];
  bool _isLoading = true;
  StreamSubscription<DocumentSnapshot>? _profileSub;

  @override
  void initState() {
    super.initState();
    _subscribeToProfile();
  }

  void _subscribeToProfile() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    _profileSub = FirebaseFirestore.instance
        .collection('profiles')
        .doc(uid)
        .snapshots()
        .listen((doc) {
      if (!mounted) return;
      setState(() {
        _classLevel = doc.exists ? (doc.data()!['class'] as String?) : null;
        final raw = doc.data()?['watched_video_urls'];
        _watchedUrls = raw is List ? List<String>.from(raw) : [];
        _isLoading = false;
      });
    }, onError: (_) {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }

  Future<void> _loadProfile() async {}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = const Color(0xFF964408);
    final bg = isDark ? theme.scaffoldBackgroundColor : const Color(0xFFFFF8F6);
    final onSurface = const Color(0xFF201A18);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primary, size: 24),
          onPressed: () =>
              widget.onBack != null ? widget.onBack!() : Navigator.pop(context),
        ),
        title: Text(
          widget.subject != null ? '${widget.subject} Chapters' : 'Subjects',
          style: GoogleFonts.sourceSerif4(
            color: primary,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFF554339)),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFDBCA), width: 2),
                image: const DecorationImage(
                  image: AssetImage('assets/images/logo.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : _classLevel == null
              ? _buildNoProfileState(primary)
              : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              children: [
                if (widget.subject == null)
                  ..._buildSubjectsList()
                else ...[
                  _buildProgressHeader(context),
                  const SizedBox(height: 32),
                  Text(
                    'Chapters',
                    style: GoogleFonts.sourceSerif4(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildChaptersList(),
                ],
              ],
            ),
    );
  }

  Widget _buildProgressHeader(BuildContext context) {
    // Fetch real video counts from Firestore for the current class
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chapters')
          .where('class_level', isEqualTo: _classLevel)
          .where('subject', isEqualTo: 'Mathematics')
          .snapshots(),
      builder: (ctx, snap) {
        final docs = snap.data?.docs ?? [];
        int totalVideos = 0;
        int watchedVideos = 0;
        for (final doc in docs) {
          final d = doc.data() as Map<String, dynamic>;
          final basics = (d['basics_videos'] as List?) ?? [];
          final exercises = (d['exercise_videos'] as List?) ?? [];
          final allVideos = [...basics, ...exercises];
          totalVideos += allVideos.length;
          for (final v in allVideos) {
            final url = (v as Map)['url'] ?? '';
            if (url.isNotEmpty && _watchedUrls.contains(url)) {
              watchedVideos++;
            }
          }
        }
        final progress = totalVideos > 0 ? watchedVideos / totalVideos : 0.0;
        final label = totalVideos > 0
            ? '$watchedVideos/$totalVideos Lessons'
            : 'No lessons yet';

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFB55C22),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF964408).withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF964408).withOpacity(0.2),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CURRENT PROGRESS',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withOpacity(0.8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            style: GoogleFonts.sourceSerif4(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFF8F6)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/progress_icon.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSubjectsList() {
    final subjects = [
      {
        'title': 'Mathematics',
        'progress': 0.0,
        'assetPath': 'assets/images/math_icon.jpg',
        'progressColor': const Color(0xFF964408),
        'progressBgColor': const Color(0xFFF7ECE8),
        'comingSoon': false,
      },
      {
        'title': 'Science',
        'progress': 0.0,
        'assetPath': 'assets/images/science_icon.jpg',
        'progressColor': const Color(0xFF703020),
        'progressBgColor': const Color(0xFFF7ECE8),
        'comingSoon': true,
      },
      {
        'title': 'Social Science',
        'progress': 0.0,
        'assetPath': 'assets/images/social_icon.jpg',
        'progressColor': const Color(0xFF625D5C),
        'progressBgColor': const Color(0xFFEBE0D8),
        'comingSoon': true,
      },
    ];

    return subjects.map((subj) {
      final title = subj['title'] as String;
      final progressColor = subj['progressColor'] as Color;
      final progressBgColor = subj['progressBgColor'] as Color;
      final assetPath = subj['assetPath'] as String;
      final comingSoon = subj['comingSoon'] as bool;

      // For Mathematics, fetch real progress from Firestore
      if (!comingSoon) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chapters')
              .where('class_level', isEqualTo: _classLevel)
              .where('subject', isEqualTo: title)
              .snapshots(),
          builder: (ctx, snap) {
            final docs = snap.data?.docs ?? [];
            // Count total videos and watched videos across all chapters
            int totalVideos = 0;
            int watchedVideos = 0;
            for (final doc in docs) {
              final d = doc.data() as Map<String, dynamic>;
              final basics = (d['basics_videos'] as List?) ?? [];
              final exercises = (d['exercise_videos'] as List?) ?? [];
              final allVideos = [...basics, ...exercises];
              totalVideos += allVideos.length;
              for (final v in allVideos) {
                final url = (v as Map)['url'] ?? '';
                if (url.isNotEmpty && _watchedUrls.contains(url)) {
                  watchedVideos++;
                }
              }
            }
            final progress = totalVideos > 0 ? watchedVideos / totalVideos : 0.0;
            final progressPercent = (progress * 100).toInt();

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChaptersScreen(
                        subject: title,
                        onBack: widget.onBack,
                        onOpenChapter: widget.onOpenChapter,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF7ECE8), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7ECE8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(assetPath, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 64,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    title,
                                    style: GoogleFonts.sourceSerif4(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E1A17),
                                    ),
                                  ),
                                  Text(
                                    totalVideos > 0 ? '$totalVideos lessons' : 'No lessons',
                                    style: GoogleFonts.manrope(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF887368),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: progressBgColor,
                                        valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '$progressPercent%',
                                    style: GoogleFonts.manrope(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF4A3C31),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }

      // Coming Soon subjects (Science, Social Science)
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0EE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0D5CF), width: 1.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBE0D8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      1, 0,
                        ]),
                        child: Image.asset(assetPath, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 64,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                title,
                                style: GoogleFonts.sourceSerif4(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF9E9087),
                                ),
                              ),
                              const Icon(
                                Icons.lock_outline_rounded,
                                color: Color(0xFF9E9087),
                                size: 18,
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            'Coming Soon',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9E9087),
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Coming Soon badge
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF887368),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'COMING SOON',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildChaptersList() {
    Query query = FirebaseFirestore.instance
        .collection('chapters')
        .where('class_level', isEqualTo: _classLevel);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (ctx, snap) {
        if (snap.hasError) {
          return _buildError(snap.error.toString());
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return Center(
              child: Padding(
            padding: const EdgeInsets.all(40),
            child: CircularProgressIndicator(color: const Color(0xFF964408)),
          ));
        }

        var docs = snap.data?.docs ?? [];

        if (widget.subject != null) {
          docs = docs.where((d) {
            final dd = d.data() as Map<String, dynamic>;
            return dd['subject'] == widget.subject;
          }).toList();
        }

        final sortedDocs = docs.toList()
          ..sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            num aOrder = num.tryParse(aData['order']?.toString() ?? '') ?? 999;
            num bOrder = num.tryParse(bData['order']?.toString() ?? '') ?? 999;
            return aOrder.compareTo(bOrder);
          });

        if (sortedDocs.isEmpty) return _buildEmptyState();

        return Column(
          children: [
            for (int i = 0; i < sortedDocs.length; i++)
              _buildChapterCard(
                  sortedDocs[i].id,
                  sortedDocs[i].data() as Map<String, dynamic>,
                  i),
          ],
        );
      },
    );
  }

  Widget _buildChapterCard(String chapterId, Map<String, dynamic> data, int index) {
    final primary = const Color(0xFF964408);
    final onSurface = const Color(0xFF201A18);
    final onSurfaceVariant = const Color(0xFF554339);

    final order = data['order'] ?? data['module_number'] ?? (index + 1);
    final title = data['name'] ?? data['title'] ?? 'Chapter $order';
    final desc = data['description'] as String? ?? 'Understand the basic concepts of $title.';
    final isLocked = data['isLocked'] == true || data['locked'] == true;
    final isCompleted = data['isCompleted'] == true;
    final isInProgress = !isLocked && !isCompleted;

    final orderStr = order.toString().padLeft(2, '0');

    if (isCompleted) {
      return _buildCompletedCard(chapterId, title, desc, orderStr, onSurface, onSurfaceVariant, primary);
    } else if (isInProgress) {
      return _buildActiveCard(chapterId, title, desc, orderStr, onSurface, onSurfaceVariant, primary);
    } else {
      return _buildLockedCard(chapterId, title, desc, orderStr, onSurface, onSurfaceVariant, primary);
    }
  }

  Widget _buildCompletedCard(String id, String title, String desc, String orderStr, Color onSurface, Color onSurfaceVariant, Color primary) {
    return GestureDetector(
      onTap: () => _openChapter(id, title, desc, primary),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF201A18).withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF7ECE8),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                orderStr,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.sourceSerif4(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: primary, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            'COMPLETED',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: primary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: onSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Review',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveCard(String id, String title, String desc, String orderStr, Color onSurface, Color onSurfaceVariant, Color primary) {
    return GestureDetector(
      onTap: () => _openChapter(id, title, desc, primary),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFDBCA),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                orderStr,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF331200),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.sourceSerif4(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB55C22),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'ACTIVE',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '4/5 Lessons',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          color: onSurfaceVariant,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'Continue',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedCard(String id, String title, String desc, String orderStr, Color onSurface, Color onSurfaceVariant, Color primary) {
    return Opacity(
      opacity: 0.75,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFFDF1ED),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDBC1B5).withOpacity(0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEBE0DC).withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                orderStr,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF887368),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.sourceSerif4(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF887368),
                          ),
                        ),
                      ),
                      const Icon(Icons.lock, color: Color(0xFF887368), size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: const Color(0xFF887368),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Locked',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          color: const Color(0xFF887368),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6DEDC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Start',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF676160),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openChapter(String id, String title, String desc, Color primary) {
    if (widget.onOpenChapter != null) {
      widget.onOpenChapter!(id, title, desc, Icons.book, primary);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChapterDetailScreen(
            chapterId: id,
            chapterTitle: title,
            chapterDescription: desc,
            accentColor: primary,
            chapterIcon: Icons.book,
          ),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    final primary = const Color(0xFF964408);
    final onSurface = const Color(0xFF201A18);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.menu_book_outlined, size: 42, color: primary),
          ),
          const SizedBox(height: 20),
          Text(
            'Coming Soon!',
            style: GoogleFonts.sourceSerif4(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We are currently preparing the chapters.\nPlease check back later!',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: onSurface.withOpacity(0.55),
              height: 1.6,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildNoProfileState(Color primary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_outline_rounded, size: 42, color: primary),
            ),
            const SizedBox(height: 20),
            Text(
              'Profile Incomplete',
              style: GoogleFonts.sourceSerif4(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF201A18),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please set your Class and Board\nin your Profile to load chapters.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: const Color(0xFF554339),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          'Error loading chapters:\n$error',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            color: const Color(0xFF554339).withOpacity(0.55),
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

