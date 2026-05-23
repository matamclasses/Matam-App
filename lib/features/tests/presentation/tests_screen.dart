import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matam/features/tests/presentation/test_take_screen.dart';

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});
  @override
  _TestsScreenState createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  String? _classLevel;
  String? _board;
  String? _expandedSubject;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(uid)
          .get();
      if (mounted) {
        setState(() {
          _classLevel = doc.exists ? (doc.data()!['class'] as String?) : null;
          _board = doc.exists ? (doc.data()!['board'] as String?) : null;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = theme.scaffoldBackgroundColor;
    final primary = theme.primaryColor;
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF964408)))
            : _classLevel == null
                ? _buildNoProfileState()
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // ── Header ──────────────────────────────────────────────
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Gradient banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFF964408), Color(0xFFB55C22)],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tests & Quizzes',
                                    style: GoogleFonts.sourceSerif4(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Track your exam readiness',
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.75),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  // Stats row
                                  Row(children: [
                                    _buildStatChip(
                                      context,
                                      icon: Icons.quiz_rounded,
                                      label: 'Practice',
                                      value: 'Tests',
                                      color: Colors.white,
                                      bgColor: Colors.white.withOpacity(0.15),
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatChip(
                                      context,
                                      icon: Icons.emoji_events_rounded,
                                      label: 'Best Score',
                                      value: '--',
                                      color: Colors.white,
                                      bgColor: Colors.white.withOpacity(0.15),
                                    ),
                                  ]),
                                ],
                              ),
                            ),

                            // Section label
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                              child: Text(
                                'SUBJECTS',
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),

                      // ── Subject tiles ─────────────────────────────────────
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            ...[
                              {
                                'name': 'Mathematics',
                                'assetPath': 'assets/images/math_icon.jpg',
                                'color': const Color(0xFF964408),
                                'comingSoon': false,
                              },
                              {
                                'name': 'Science',
                                'assetPath': 'assets/images/science_icon.jpg',
                                'color': const Color(0xFF703020),
                                'comingSoon': true,
                              },
                              {
                                'name': 'Social Science',
                                'assetPath': 'assets/images/social_icon.jpg',
                                'color': const Color(0xFF625D5C),
                                'comingSoon': true,
                              },
                            ].map((subj) {
                              final subjectName = subj['name'] as String;
                              final comingSoon = subj['comingSoon'] as bool;
                              final isExpanded = !comingSoon && _expandedSubject == subjectName;
                              final color = subj['color'] as Color;

                              return _buildSubjectSection(
                                subjectName: subjectName,
                                assetPath: subj['assetPath'] as String,
                                color: color,
                                isExpanded: isExpanded,
                                comingSoon: comingSoon,
                              );
                            }),
                          ]),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildNoProfileState() {
    const primary = Color(0xFF964408);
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
              child: const Icon(Icons.person_outline_rounded, size: 42, color: primary),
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
              'Please set your Class and Board\nin your Profile to load tests.',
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


  Widget _buildStatChip(BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    Color? bgColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg = bgColor ?? (isDark ? color.withOpacity(0.15) : color.withOpacity(0.08));
    final textColor = bgColor != null ? color : Theme.of(context).colorScheme.onSurface;
    final subtextColor = bgColor != null ? color.withOpacity(0.8) : Theme.of(context).colorScheme.onSurface.withOpacity(0.55);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(bgColor != null ? 0.2 : 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              value,
              style: GoogleFonts.sourceSerif4(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 11,
                color: subtextColor,
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _buildSubjectSection({
    required String subjectName,
    required String assetPath,
    required Color color,
    required bool isExpanded,
    bool comingSoon = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.cardColor;
    final borderColor = isDark ? const Color(0xFF2E2927) : const Color(0xFFEDE8DF);
    final onSurface = theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Subject header card
          GestureDetector(
            onTap: comingSoon
                ? null
                : () {
                    setState(() {
                      _expandedSubject = isExpanded ? null : subjectName;
                    });
                  },
            child: Stack(
              children: [
                ColorFiltered(
                  colorFilter: comingSoon
                      ? const ColorFilter.matrix([
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      1, 0,
                        ])
                      : const ColorFilter.mode(
                          Colors.transparent, BlendMode.color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: isExpanded
                          ? (isDark ? color.withOpacity(0.15) : color.withOpacity(0.07))
                          : cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isExpanded ? color.withOpacity(0.35) : borderColor,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.15 : 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7ECE8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            assetPath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subjectName,
                              style: GoogleFonts.sourceSerif4(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              comingSoon
                                  ? 'Content coming soon'
                                  : isExpanded ? 'Tap to collapse' : 'Tap to explore tests',
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                color: onSurface.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      comingSoon
                          ? const Icon(
                              Icons.lock_rounded,
                              color: Color(0xFF887368),
                              size: 22,
                            )
                          : AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: color,
                                size: 26,
                              ),
                            ),
                    ]),
                  ),
                ),
                // Coming Soon badge
                if (comingSoon)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A3C31),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'COMING SOON',
                        style: GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Expanded tests list (never for comingSoon)
          if (!comingSoon)
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity, height: 0),
              secondChild: isExpanded
                  ? _buildTestsList(subjectName, color)
                  : const SizedBox(),
              crossFadeState:
                  isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
              sizeCurve: Curves.easeInOut,
            ),
        ],
      ),
    );
  }

  Widget _buildTestsList(String subjectName, Color subjectColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tests')
          .where('class_level', isEqualTo: _classLevel)
          .where('board_type', isEqualTo: _board)
          .where('subject', isEqualTo: subjectName)
          .snapshots(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(color: subjectColor),
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) return _buildEmptyState();

        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: [
              for (int i = 0; i < docs.length; i++)
                _buildTestCard(
                  docs[i].id,
                  docs[i].data() as Map<String, dynamic>,
                  i,
                  subjectColor,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final primary = Theme.of(context).primaryColor;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.quiz_outlined, size: 36, color: primary),
        ),
        const SizedBox(height: 16),
        Text(
          'No Tests Yet',
          style: GoogleFonts.sourceSerif4(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tests uploaded by your teacher\nwill appear here.',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 13,
            color: onSurface.withOpacity(0.5),
            height: 1.6,
          ),
        ),
      ]),
    );
  }

  Widget _buildTestCard(
      String id, Map<String, dynamic> data, int index, Color subjectColor) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF231F1D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2E2927) : const Color(0xFFEDE8DF);
    final onSurface = theme.colorScheme.onSurface;
    final primary = theme.primaryColor;

    final questions = (data['questions'] as List?)?.length ?? 0;
    final title = data['title'] ?? 'Quiz ${index + 1}';
    final difficulty = data['difficulty'] ?? 'Medium';
    final timeLimit = data['time_limit'] ?? 30;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.12 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: subjectColor.withOpacity(isDark ? 0.15 : 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.quiz_rounded, color: subjectColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.help_outline_rounded,
                      size: 12, color: onSurface.withOpacity(0.4)),
                  const SizedBox(width: 4),
                  Text(
                    '$questions Questions',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(Icons.timer_outlined,
                      size: 12, color: onSurface.withOpacity(0.4)),
                  const SizedBox(width: 4),
                  Text(
                    '$timeLimit min',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: onSurface.withOpacity(0.5),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          _buildDifficultyBadge(difficulty),
        ]),
        const SizedBox(height: 14),
        // Begin Test button
        GestureDetector(
          onTap: questions > 0
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TestTakeScreen(
                        testId: id,
                        testTitle: title,
                        questions: data['questions'] as List,
                      ),
                    ),
                  )
              : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: questions > 0 ? primary : borderColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                questions > 0 ? 'Begin Test' : 'No Questions Yet',
                style: GoogleFonts.manrope(
                  color: questions > 0 ? Colors.white : onSurface.withOpacity(0.4),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildDifficultyBadge(String level) {
    Color color;
    switch (level.toLowerCase()) {
      case 'easy':
        color = const Color(0xFF059669);
        break;
      case 'hard':
        color = const Color(0xFFDC2626);
        break;
      default:
        color = const Color(0xFFD97706);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        level,
        style: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
