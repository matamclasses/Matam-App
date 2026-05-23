import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:matam/features/auth/presentation/login_screen.dart';
import 'package:matam/features/splash/splash_screen.dart';
import 'package:matam/features/onboarding/board_selection_screen.dart';

class GenderSelectionScreen extends StatefulWidget {
  const GenderSelectionScreen({super.key});

  @override
  State<GenderSelectionScreen> createState() => _GenderSelectionScreenState();
}

class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
  String? _selectedGender; // 'Male' or 'Female'

  // Brand colors matching the Academic Modernist design
  static const _terracotta = Color(0xFF964408);
  static const _cream = Color(0xFFFFF8F6);
  static const _cardBg = Colors.white;
  static const _labelColor = Color(0xFF887368);
  static const _surfaceVariant = Color(0xFFEBE0DC);

  void _onGenderSelected(String gender) {
    setState(() {
      _selectedGender = gender;
    });
  }

  void _onCompleteSetup() {
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select an option',
            style: GoogleFonts.manrope(color: Colors.white),
          ),
          backgroundColor: _terracotta,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Pass gender to board selection screen so it can be saved later
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BoardSelectionScreen(gender: _selectedGender!)),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _terracotta),
          onPressed: () async {
            // Sign out and return to Login Screen since this is the first step
            await FirebaseAuth.instance.signOut();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          },
        ),
        title: Text(
          'Matam',
          style: GoogleFonts.sourceSerif4(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: _terracotta,
            fontStyle: FontStyle.italic,
          ),
        ),
        centerTitle: true,

      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),



              // ── Header Title ──────────────────────────────────────────────
              Text(
                'Help us personalize your journey',
                textAlign: TextAlign.center,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A18),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 48),

              // ── Gender Selection Cards ─────────────────────────────────────
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _buildGenderCard(
                        title: 'Male',
                        assetPath: 'assets/images/male_avatar.png',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildGenderCard(
                        title: 'Female',
                        assetPath: 'assets/images/female_avatar.png',
                      ),
                    ),
                  ],
                ),
              ),
              
              // ── Bottom Action Button ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _onCompleteSetup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _terracotta,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: _terracotta.withOpacity(0.4),
                    ),
                    child: Text(
                      "Let's Begin",
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderCard({required String title, required String assetPath}) {
    final isSelected = _selectedGender == title;

    return GestureDetector(
      onTap: () => _onGenderSelected(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? _terracotta : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? _terracotta.withOpacity(0.15) 
                  : Colors.black.withOpacity(0.04),
              blurRadius: isSelected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      title == 'Male' ? Icons.boy_rounded : Icons.girl_rounded,
                      size: 80,
                      color: _labelColor.withOpacity(0.5),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.sourceSerif4(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isSelected ? _terracotta : const Color(0xFF554339),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
