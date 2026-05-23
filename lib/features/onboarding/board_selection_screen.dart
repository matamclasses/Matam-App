import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:matam/features/auth/presentation/login_screen.dart';
import 'package:matam/features/splash/splash_screen.dart';
import 'package:matam/features/onboarding/class_selection_screen.dart';

class BoardSelectionScreen extends StatefulWidget {
  final String gender;
  const BoardSelectionScreen({super.key, required this.gender});

  @override
  State<BoardSelectionScreen> createState() => _BoardSelectionScreenState();
}

class _BoardSelectionScreenState extends State<BoardSelectionScreen> {
  String? _selectedBoard; // 'CBSE' or 'BOSEM'

  // Brand colors matching the Academic Modernist design
  static const _terracotta = Color(0xFF964408);
  static const _cream = Color(0xFFFFF8F6);
  static const _cardBg = Colors.white;
  static const _outlineVariant = Color(0xFFDBC1B5);
  static const _surfaceContainer = Color(0xFFF7ECE8);
  static const _primaryFixed = Color(0xFFFFDBCA);

  void _onBoardSelected(String board) {
    setState(() {
      _selectedBoard = board;
    });
  }

  void _onContinue() {
    if (_selectedBoard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a board',
            style: GoogleFonts.manrope(color: Colors.white),
          ),
          backgroundColor: _terracotta,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Pass gender and board to Class Selection
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClassSelectionScreen(
          gender: widget.gender,
          board: _selectedBoard!,
        ),
      ),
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
          onPressed: () => Navigator.pop(context),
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
              const SizedBox(height: 32),

              // ── Page Title ──────────────────────────────────────────────
              Text(
                'Select your Board',
                textAlign: TextAlign.center,
                style: GoogleFonts.sourceSerif4(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF201A18),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 48),

              // ── Board Selection Cards ─────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildBoardCard(
                        title: 'CBSE',
                        icon: Icons.school_rounded,
                        isSelected: _selectedBoard == 'CBSE',
                      ),
                      const SizedBox(height: 24),
                      _buildBoardCard(
                        title: 'BOSEM',
                        icon: Icons.menu_book_rounded,
                        isSelected: _selectedBoard == 'BOSEM',
                      ),
                    ],
                  ),
                ),
              ),
              
              // ── Bottom Action Button ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _onContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB55C22), // primary-container
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFFB55C22).withOpacity(0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "CONTINUE TO GRADE SELECTION",
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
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

  Widget _buildBoardCard({
    required String title,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onBoardSelected(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _terracotta : _outlineVariant,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3D2314).withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryFixed : _surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: isSelected ? _terracotta : const Color(0xFF625D5C),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF201A18),
                  ),
                ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: -8,
                right: -8,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: _terracotta,
                  size: 28,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
