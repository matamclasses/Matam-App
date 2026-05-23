import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:matam/features/auth/presentation/login_screen.dart';
import 'package:matam/features/onboarding/gender_selection_screen.dart';
import 'package:matam/features/home/presentation/home_screen.dart';
import 'package:matam/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;
  String _welcomeText = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _ctrl, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)));
    _scale = Tween<double>(begin: 0.8, end: 1).animate(CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)));
    _ctrl.forward();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;

    if (user != null) {
      setState(() => _welcomeText =
          'Welcome back, ${user.email?.split('@')[0] ?? 'Student'}!');

      // Admin check
      if (user.email == 'admin@matamclass.com') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
        return;
      }

      try {
        final profileSnap = await FirebaseFirestore.instance
            .collection('profiles')
            .doc(user.uid)
            .get();
        if (!mounted) return;
        if (!profileSnap.exists) {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const GenderSelectionScreen()));
        } else {
          final profileData = profileSnap.data() as Map<String, dynamic>?;
          final hasClassLevel = profileData?['class'] != null && (profileData!['class'] as String).isNotEmpty;
          if (!hasClassLevel) {
            // Profile exists but onboarding is incomplete — restart onboarding
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const GenderSelectionScreen()));
          } else {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          }
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _welcomeText = "Firebase Error: Please create the Firestore Database in your Console!";
        });
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

      // Mark that the app has been launched!
      if (isFirstLaunch) {
        await prefs.setBool('isFirstLaunch', false);
      }

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Light Theme matches Dashboard: #F9F7EF / #031634
    // Dark Theme matches Dashboard:  #031634 / #FFFFFF
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final primaryColor = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fade,
                child: Transform.scale(
                  scale: _scale.value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text('MATAM',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4,
                                color: textColor,
                              )),
                      const SizedBox(height: 16),
                      Text(_welcomeText,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: isDark
                                        ? const Color(0xFFACC1DC)
                                        : const Color(0xFF6B7280),
                                    fontWeight: FontWeight.w600,
                                  )),
                      const SizedBox(height: 60),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(primaryColor),
                          strokeWidth: 3,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }),
      ),
    );
  }
}
