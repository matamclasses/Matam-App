import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:matam/core/providers/theme_provider.dart';
import 'package:matam/core/services/firebase_service.dart';
import 'package:matam/features/chapters/presentation/chapters_screen.dart';
import 'package:matam/features/chapters/presentation/chapter_detail_screen.dart';
import 'package:matam/features/tests/presentation/tests_screen.dart';
import 'package:matam/features/profile/presentation/profile_tab.dart';
import 'package:matam/features/video/presentation/video_player_screen.dart';
import 'package:matam/features/subscription/presentation/subscription_screen.dart';
import 'package:google_fonts/google_fonts.dart';

// Per-chapter accent & icon palettes (shared with chapters_screen)
// These will be resolved at runtime via theme
final _accents = <Color>[
  const Color(0xFF964408), // terracotta - from new theme
  const Color(0xFFB55C22),
  const Color(0xFFDC2626),
  const Color(0xFF964408),
  const Color(0xFFD97706),
  const Color(0xFF7A6B5D),
];
const _chapterIcons = [
  Icons.calculate_rounded,
  Icons.functions_rounded,
  Icons.ssid_chart_rounded,
  Icons.shape_line_rounded,
  Icons.straighten_rounded,
  Icons.auto_graph_rounded,
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

  // Quotes removed for simplified dashboard

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int _currentCarouselIndex = 0;
  int _currentSubjectIndex = 1;
  late PageController _carouselController;
  late PageController _subjectController;
  Timer? _carouselTimer;

  // Profile data (live from Firestore stream)
  String _userName = 'Student';
  String _classLevel = '';
  String _board = '';
  Map<String, dynamic>? _lastWatched;
  int _watchSeconds = 0; // total video watch time in seconds
  DateTime? _signupDate;
  String? _gender;
  StreamSubscription<DocumentSnapshot>? _profileSub;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController(viewportFraction: 1.0, initialPage: 0);
    _subjectController = PageController(viewportFraction: 0.55, initialPage: 1); // Not used anymore but kept to avoid variable reference errors below
    _startCarouselTimer();
    _subscribeToProfile();
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselController.hasClients) {
        int nextPage = (_currentCarouselIndex + 1) % 2;
        _carouselController.animateToPage(nextPage,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut);
      }
    });
  }

  void _subscribeToProfile() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _profileSub = FirebaseFirestore.instance
        .collection('profiles')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
      if (!mounted) return;
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _userName = (data['name'] as String?)?.split(' ')[0] ??
              (data['fullName'] as String?)?.split(' ')[0] ??
              user.email?.split('@')[0] ??
              'Student';
          _classLevel = data['class'] ?? '';
          _board = data['board'] ?? '';
          _lastWatched = data['last_watched'] as Map<String, dynamic>?;
          _watchSeconds = (data['total_watch_seconds'] as num?)?.toInt() ?? 0;
          _gender = data['gender'] as String?;
          _signupDate = (data['createdAt'] as Timestamp?)?.toDate() ?? FirebaseAuth.instance.currentUser?.metadata.creationTime;
        });
      } else {
        setState(() {
          _userName = user.email?.split('@')[0] ?? 'Student';
          _gender = null;
          _signupDate = FirebaseAuth.instance.currentUser?.metadata.creationTime;
        });
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselController.dispose();
    _subjectController.dispose();
    _profileSub?.cancel();
    super.dispose();
  }

  // Keep pull-to-refresh working (just triggers a manual setState re-draw)
  Future<void> _loadProfile() async => setState(() {});

  String _getOfferTimerText() {
    if (_signupDate == null) return 'Offer ends soon';
    final expiryDate = _signupDate!.add(const Duration(days: 30));
    final now = DateTime.now();
    final difference = expiryDate.difference(now);
    
    if (difference.isNegative) {
      return 'Offer expired';
    }
    
    final days = difference.inDays;
    final hours = difference.inHours % 24;
    
    if (days > 0) {
      return 'Ends in $days days';
    } else {
      return 'Ends in $hours hrs';
    }
  }

  // â”€â”€ Routing â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 1:
        return ChaptersScreen(onBack: () => setState(() => _currentIndex = 0));
      case 2:
        return const TestsScreen();
      case 3:
        return const ProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  // â”€â”€ Colours â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _scaffoldBg => _isDark ? Theme.of(context).scaffoldBackgroundColor : const Color(0xFFFFF8F5);
  Color get _cardBg => Theme.of(context).cardColor;
  Color get _titleColor => Theme.of(context).colorScheme.onSurface;
  Color get _subtitleColor => Theme.of(context).colorScheme.secondary;
  Color get _borderColor => Theme.of(context).dividerColor;

  // â”€â”€ Home Tab â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildHomeTab() {
    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      onRefresh: _loadProfile,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _buildHeader(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _buildHeroCard(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _buildQuickActions(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _buildSubjectsSection(),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }

  // Greeting
  Widget _buildGreeting() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, $_userName!',
          style: GoogleFonts.sourceSerif4(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: _titleColor,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Welcome back to your learning journey.',
          style: GoogleFonts.manrope(
            fontSize: 13,
            color: _subtitleColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Hero Promo Card — Carousel with two slides
  Widget _buildHeroCard() {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView(
            controller: _carouselController,
            onPageChanged: (i) => setState(() => _currentCarouselIndex = i),
            children: [
              // Slide 1: Special Offer
              _buildOfferCard(),
              // Slide 2: Upcoming Live Test
              _buildLiveTestCard(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Dot indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (i) {
            final isActive = i == _currentCarouselIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: isActive ? 24 : 6,
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF964408) : const Color(0xFFDBC1B5),
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildOfferCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF964408), Color(0xFFB55C22)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF964408).withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative gift box
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: CustomPaint(
                size: const Size(110, 120),
                painter: _GiftBoxPainter(color: Colors.white.withOpacity(0.18)),
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB68E).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFFB68E).withOpacity(0.5), width: 1),
                      ),
                      child: Text(
                        'SPECIAL OFFER',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 9,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_outlined, color: Colors.white, size: 10),
                          const SizedBox(width: 4),
                          Text(
                            _getOfferTimerText(),
                            style: GoogleFonts.manrope(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '50% Off on\nMonthly Pro',
                  style: GoogleFonts.sourceSerif4(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rs. 499',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Rs. 999',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SubscriptionScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1A17),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Claim Now',
                              style: GoogleFonts.manrope(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, size: 12, color: Colors.white),
                          ],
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
    );
  }

  Widget _buildLiveTestCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5D3A2E), Color(0xFF4A2C1F)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A2C1F).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Timer watermark
          Positioned(
            right: -10,
            bottom: -10,
            child: Opacity(
              opacity: 0.15,
              child: Icon(Icons.timer_outlined, size: 130, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4ADE80),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'LIVE',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Upcoming\nLive Test',
                  style: GoogleFonts.sourceSerif4(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF964408),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Join Now',
                          style: GoogleFonts.manrope(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // â”€â”€ Hero Video Player â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildHeroCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            scrollDirection: Axis.horizontal,
            controller: _carouselController,
            onPageChanged: (index) => setState(() => _currentCarouselIndex = index),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: _buildCarouselCard(index),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final isActive = index == _currentCarouselIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: isActive ? 32 : 8,
              decoration: BoxDecoration(
                color: isActive ? Theme.of(context).colorScheme.onSurface : Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCarouselCard(int index) {
    switch (index) {
      case 0:
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: CustomPaint(
                  size: const Size(180, 180),
                  painter: _TrianglePainter(
                      color: Colors.white.withOpacity(0.1)),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('SPECIAL OFFER!',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            fontSize: 10)),
                  ),
                  const SizedBox(height: 8),
                  const Text('50% Off on\nMaths Pro',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                          height: 1.2)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text('Claim Now',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ],
              ),
            ],
          ),
        );
      case 1:
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            image: DecorationImage(
              image: const NetworkImage('https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?q=80&w=1000&auto=format&fit=crop'), // Example leaf image
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Stack(
            children: [
              Center(
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(6)),
                        child: const Text('New Video Uploaded', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Text('Understanding\nPhotosynthesis', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.2)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Text('Watch Now', style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      case 2:
      default:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: [Theme.of(context).primaryColor.withOpacity(0.8), Theme.of(context).primaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                bottom: -20,
                child: Icon(Icons.timer_rounded, size: 110, color: Colors.white.withOpacity(0.25)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('General Activity', style: TextStyle(color: Color(0xFF442816), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(height: 10),
                  const Text('Upcoming\nLive Test', style: TextStyle(color: Color(0xFF442816), fontWeight: FontWeight.w900, fontSize: 24, height: 1.1)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      elevation: 0,
                    ),
                    child: const Text('Join Now', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }

  // â”€â”€ Subject Tile â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildSubjectTile({required String title, required IconData icon, required Color iconColor}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChaptersScreen(subject: title),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _borderColor,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isDark ? 0.15 : 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon badge
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // Label + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap to explore chapters',
                      style: TextStyle(
                        fontSize: 11,
                        color: _subtitleColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: _subtitleColor,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // â”€â”€ Header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildHeader() {
    return Row(
      children: [
        // Logo Avatar
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _gender == 'Male' || _gender == 'Female' ? Colors.white : const Color(0xFFF7ECE8),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF964408).withOpacity(0.2), width: 1.5),
            image: _gender == 'Male' || _gender == 'Female' ? DecorationImage(
              image: AssetImage(_gender == 'Male' ? 'assets/images/male_avatar.png' : 'assets/images/female_avatar.png'),
              fit: BoxFit.cover,
            ) : null,
          ),
          child: _gender == 'Male' || _gender == 'Female' ? null : Center(
            child: Text(
              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF964408),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME BACK',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: const Color(0xFF8B7B74),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _userName,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF964408),
                ),
              ),
            ],
          ),
        ),
        // Notification bell with badge
        _buildNotificationBell(),
        const SizedBox(width: 12),
        // Settings gear
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Color(0xFFEDE5DF),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.settings_outlined,
            color: Color(0xFF4A3C31),
            size: 24,
          ),
        ),
      ],
    );
  }

  // â”€â”€ Notification Bell â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildNotificationBell() {
    final stream = FirebaseService.getNotificationsStream();
    if (stream == null) {
      return Icon(Icons.notifications_none_rounded,
          color: _subtitleColor, size: 26);
    }

    return StreamBuilder<List<DocumentSnapshot>>(
      stream: stream,
      builder: (context, snap) {
        final docs = snap.data ?? [];
        final unreadCount = docs
            .where((d) {
              final data = d.data() as Map<String, dynamic>;
              return data.containsKey('isRead') && data['isRead'] != true;
            })
            .length;

        return GestureDetector(
          onTap: () => _showNotificationsSheet(docs),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE5DF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unreadCount > 0
                      ? Icons.notifications_rounded
                      : Icons.notifications_none_rounded,
                  color: const Color(0xFF4A3C31),
                  size: 24,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // â”€â”€ Notifications Bottom Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  void _showNotificationsSheet(List<DocumentSnapshot> docs) {
    // Mark all unread personal notifications as read immediately when sheet opens
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if (data.containsKey('isRead') && data['isRead'] != true) {
        FirebaseService.markNotificationRead(doc.id);
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final stream = FirebaseService.getNotificationsStream();
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.notifications_rounded,
                        color: Theme.of(context).primaryColor, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _titleColor,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                  height: 1,
                  color: Theme.of(context).dividerColor),
              // Notification list
              Expanded(
                child: stream == null
                    ? Center(
                        child: Text('Not logged in',
                            style: TextStyle(color: _subtitleColor)))
                    : StreamBuilder<List<DocumentSnapshot>>(
                        stream: stream,
                        builder: (_, snap) {
                          final notifs = snap.data ?? [];

                          if (notifs.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.notifications_off_outlined,
                                      size: 48, color: _subtitleColor),
                                  const SizedBox(height: 12),
                                  Text('No notifications yet',
                                      style: TextStyle(
                                          color: _subtitleColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            itemCount: notifs.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final data =
                                  notifs[i].data() as Map<String, dynamic>;
                              final title = data['title'] ?? '';
                              final body = data['body'] ?? '';
                              final isRead = data['isRead'] == true;
                              final type = data['type'] ?? 'system';
                              final createdAt =
                                  (data['createdAt'] as Timestamp?)?.toDate();
                              final timeStr =
                                  createdAt != null ? _timeAgo(createdAt) : '';

                              IconData icon;
                              Color iconColor;
                              switch (type) {
                                case 'welcome':
                                  icon = Icons.celebration_rounded;
                                  iconColor = const Color(0xFFF59E0B);
                                  break;
                                case 'admin':
                                  icon = Icons.campaign_rounded;
                                  iconColor = Theme.of(context).primaryColor;
                                  break;
                                default:
                                  icon = Icons.info_outline_rounded;
                                  iconColor = const Color(0xFF6B7280);
                              }

                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isRead
                                      ? (_isDark
                                          ? Theme.of(context).colorScheme.surfaceContainerHighest
                                          : const Color(0xFFFAFAFA))
                                      : (_isDark
                                          ? Theme.of(context).colorScheme.secondaryContainer
                                          : const Color(0xFFEEF1FF)),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isRead
                                        ? Theme.of(context).dividerColor
                                        : Theme.of(context).primaryColor.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: iconColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(icon,
                                          color: iconColor, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isRead
                                                  ? FontWeight.w600
                                                  : FontWeight.w800,
                                              color: _titleColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            body,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: _subtitleColor,
                                              height: 1.4,
                                            ),
                                          ),
                                          if (timeStr.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              timeStr,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: _subtitleColor
                                                    .withOpacity(0.7),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (!isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(top: 6),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E1A17),
          ),
        ),
        const SizedBox(height: 16),
        _buildQuickActionItem(
          title: 'Chapters',
          subtitle: 'Explore all chapters',
          icon: Icons.menu_book_rounded,
          onTap: () => setState(() => _currentIndex = 1),
        ),
        const SizedBox(height: 12),
        _buildQuickActionItem(
          title: 'Tests',
          subtitle: 'Take new practice tests',
          icon: Icons.quiz_outlined,
          onTap: () => setState(() => _currentIndex = 2),
        ),
      ],
    );
  }

  Widget _buildQuickActionItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF5F2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEBE0D8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF964408), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E1A17),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B5E55),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF6B5E55),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectsSection() {
    final subjects = [
      {
        'title': 'Mathematics',
        'assetPath': 'assets/images/math_icon.jpg',
        'progressColor': const Color(0xFF964408),
        'progressBgColor': const Color(0xFFF7ECE8),
        'comingSoon': false,
      },
      {
        'title': 'Science',
        'assetPath': 'assets/images/science_icon.jpg',
        'progressColor': const Color(0xFF703020),
        'progressBgColor': const Color(0xFFF7ECE8),
        'comingSoon': true,
      },
      {
        'title': 'Social Science',
        'assetPath': 'assets/images/social_icon.jpg',
        'progressColor': const Color(0xFF625D5C),
        'progressBgColor': const Color(0xFFEBE0D8),
        'comingSoon': true,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subjects',
              style: GoogleFonts.sourceSerif4(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E1A17),
              ),
            ),
            Row(
              children: [
                Text(
                  'Popular',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF964408),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.expand_more_rounded,
                  color: Color(0xFF964408),
                  size: 18,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...subjects.map((subj) {
          final title = subj['title'] as String;
          final progressColor = subj['progressColor'] as Color;
          final progressBgColor = subj['progressBgColor'] as Color;
          final assetPath = subj['assetPath'] as String;
          final comingSoon = subj['comingSoon'] as bool;

          final card = Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: comingSoon
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChaptersScreen(subject: title),
                        ),
                      );
                    },
              child: Stack(
                children: [
                  // Main card with optional greyscale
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
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFF7ECE8), width: 1.5),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        title,
                                        style: GoogleFonts.sourceSerif4(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF1E1A17),
                                        ),
                                      ),
                                      comingSoon
                                          ? const Icon(
                                              Icons.lock_rounded,
                                              color: Color(0xFF887368),
                                              size: 18,
                                            )
                                          : const Icon(
                                              Icons.chevron_right_rounded,
                                              color: Color(0xFF887368),
                                              size: 18,
                                            ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: 0,
                                            minHeight: 6,
                                            backgroundColor: progressBgColor,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    progressColor),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '0%',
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
                  // Coming Soon badge overlay
                  if (comingSoon)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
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
          );

          return card;
        }).toList(),
      ],
    );
  }


  // â”€â”€ Bottom Nav â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildBottomNav() {
    final items = [
      _NavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
      _NavItem(1, Icons.menu_book_rounded, Icons.menu_book_outlined, 'Learn'),
      _NavItem(2, Icons.quiz_rounded, Icons.quiz_outlined, 'Tests'),
      _NavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
    ];

    final navBg = _isDark ? const Color(0xFF1E1A17) : Colors.white;
    final navBorder = _isDark ? const Color(0xFF2E2927) : const Color(0xFFEBE0D8);
    final inactiveColor = _isDark ? const Color(0xFF9E8F8A) : const Color(0xFF6B5E55);

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        border: Border(
          top: BorderSide(color: navBorder, width: 1),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive = _currentIndex == item.index;
              final color = isActive ? Colors.white : inactiveColor;
              final bgColor = isActive ? const Color(0xFF964408) : Colors.transparent;
              
              return GestureDetector(
                onTap: () => setState(() => _currentIndex = item.index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: isActive 
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                      : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isActive ? item.activeIcon : item.inactiveIcon,
                        color: color,
                        size: 22,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// â”€â”€ Helper data class â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _NavItem {
  final int index;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  const _NavItem(this.index, this.activeIcon, this.inactiveIcon, this.label);
}

// â”€â”€ Stat Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool isDark;
  final Color cardBg;
  final Color border;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
    required this.cardBg,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleColor =
        isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);
    final titleColor = isDark ? Colors.white : const Color(0xFF1A1C2E);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.15 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon,
              size: 22,
              color:
                  isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: subtitleColor,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Quick Action Tile â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color iconBgColor;
  final Color bgColor;
  final Color darkBg;
  final bool isDark;
  final bool hasBorder;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.iconBgColor,
    required this.bgColor,
    required this.darkBg,
    required this.isDark,
    required this.hasBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBg = isDark ? darkBg : bgColor;
    final titleColor = isDark ? Colors.white : const Color(0xFF1A1C2E);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: BorderRadius.circular(20),
          border: (!isDark && hasBorder) ? Border.all(color: const Color(0xFFF3F4F6), width: 1.5) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C2333) : iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: titleColor.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Star Decoration â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _StarShape extends StatelessWidget {
  final double size;
  final double opacity;
  const _StarShape({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Icon(
        Icons.star_rounded,
        color: Colors.white,
        size: size,
      ),
    );
  }
}

// â”€â”€ Dashed Border Painter â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double borderRadius;

  _DashedBorderPainter({required this.color, required this.borderRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius)));

    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double distance = 0.0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final length = distance + dashWidth < pathMetric.length
            ? dashWidth
            : pathMetric.length - distance;
        canvas.drawPath(
            pathMetric.extractPath(distance, distance + length), paint);
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 20
      ..strokeJoin = StrokeJoin.miter
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Gift Box Painter ─────────────────────────────────────────────────────────
class _GiftBoxPainter extends CustomPainter {
  final Color color;
  _GiftBoxPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Box body (lower 65% of height)
    final boxTop = h * 0.35;
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, boxTop, w, h - boxTop),
      const Radius.circular(6),
    );
    canvas.drawRRect(boxRect, paint);

    // Lid (full width, shorter, sits on box)
    final lidTop = h * 0.28;
    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-w * 0.05, lidTop, w * 1.1, h * 0.12),
      const Radius.circular(4),
    );
    canvas.drawRRect(lidRect, paint);

    // Vertical ribbon on box
    canvas.drawLine(Offset(w / 2, boxTop), Offset(w / 2, h), paint);

    // Vertical ribbon on lid
    canvas.drawLine(Offset(w / 2, lidTop), Offset(w / 2, lidTop + h * 0.12), paint);

    // Bow left loop
    final path = Path();
    path.moveTo(w / 2, lidTop);
    path.cubicTo(w * 0.2, lidTop - h * 0.18, w * 0.05, lidTop - h * 0.05, w / 2, lidTop - h * 0.02);
    canvas.drawPath(path, paint);

    // Bow right loop
    final path2 = Path();
    path2.moveTo(w / 2, lidTop);
    path2.cubicTo(w * 0.8, lidTop - h * 0.18, w * 0.95, lidTop - h * 0.05, w / 2, lidTop - h * 0.02);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
