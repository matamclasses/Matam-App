import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:matam/features/home/presentation/home_screen.dart';

class ClassSelectionScreen extends StatefulWidget {
  final String gender;
  final String board;
  const ClassSelectionScreen({super.key, required this.gender, required this.board});

  @override
  State<ClassSelectionScreen> createState() => _ClassSelectionScreenState();
}

class _ClassSelectionScreenState extends State<ClassSelectionScreen> {
  int _selectedGradeIndex = 2; // Default to Grade 8 (index 2 in 6-12)
  bool _isSaving = false;
  final FixedExtentScrollController _scrollController =
      FixedExtentScrollController(initialItem: 2);

  // Grades list
  final List<Map<String, String>> _grades = [
    {'num': '06', 'label': 'Grade 6', 'desc': 'Middle School', 'classValue': 'Class 6'},
    {'num': '07', 'label': 'Grade 7', 'desc': 'Middle School', 'classValue': 'Class 7'},
    {'num': '08', 'label': 'Grade 8', 'desc': 'Middle School', 'classValue': 'Class 8'},
    {'num': '09', 'label': 'Grade 9', 'desc': 'High School', 'classValue': 'Class 9'},
    {'num': '10', 'label': 'Grade 10', 'desc': 'High School', 'classValue': 'Class 10'},
    {'num': '11', 'label': 'Grade 11', 'desc': 'Senior Secondary', 'classValue': 'Class 11'},
    {'num': '12', 'label': 'Grade 12', 'desc': 'Senior Secondary', 'classValue': 'Class 12'},
  ];

  // Brand colors matching the Academic Modernist design
  static const _terracotta = Color(0xFF964408);
  static const _cream = Color(0xFFFFF8F6);
  static const _labelColor = Color(0xFF887368);

  Future<void> _onNextStep() async {
    final selectedGrade = _grades[_selectedGradeIndex];
    final classValue = selectedGrade['classValue']!;
    
    setState(() => _isSaving = true);
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'User not logged in';

      // Save gender, board, and class to Firestore profile
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .set({
        'gender': widget.gender,
        'board': widget.board,
        'class': classValue,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      
      // Proceed to Home Screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save profile: $e',
            style: GoogleFonts.manrope(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
        child: Column(
          children: [
            const SizedBox(height: 32),

            // ── Page Title ──────────────────────────────────────────────
            Text(
              'Which class are you in?',
              textAlign: TextAlign.center,
              style: GoogleFonts.sourceSerif4(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF201A18),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 48),

            // ── Wheel Scroll Picker ─────────────────────────────────────
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Central Highlight area
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _terracotta.withOpacity(0.05),
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: _terracotta.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                  
                  // Left arc decoration (simulated)
                  Positioned(
                    left: MediaQuery.of(context).size.width * 0.15,
                    child: Container(
                      width: 20,
                      height: 350,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: const Color(0xFFDBC1B5).withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(350),
                          bottomLeft: Radius.circular(350),
                        ),
                      ),
                    ),
                  ),

                  // The Scroll Wheel
                  ListWheelScrollView.useDelegate(
                    controller: _scrollController,
                    itemExtent: 100,
                    physics: const FixedExtentScrollPhysics(),
                    perspective: 0.003,
                    squeeze: 1.2,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedGradeIndex = index;
                      });
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: _grades.length,
                      builder: (context, index) {
                        return _buildWheelItem(index);
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // ── Bottom Action Button ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: _isSaving
                    ? const Center(child: CircularProgressIndicator(color: _terracotta))
                    : ElevatedButton(
                        onPressed: _onNextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _terracotta,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                          shadowColor: _terracotta.withOpacity(0.4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Next Step",
                              style: GoogleFonts.manrope(
                                fontSize: 16,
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
    );
  }

  Widget _buildWheelItem(int index) {
    final grade = _grades[index];
    final isSelected = index == _selectedGradeIndex;
    
    // We calculate a simulated 'distance' from center for smooth transforms
    final distance = (index - _selectedGradeIndex).abs();
    
    // Scale and opacity based on distance
    final double scale = isSelected ? 1.0 : (distance == 1 ? 0.85 : 0.7);
    final double opacity = isSelected ? 1.0 : (distance == 1 ? 0.5 : 0.2);
    
    // X offset to create a slight curve effect as shown in design
    final double xOffset = isSelected ? 0 : (distance == 1 ? 15.0 : 30.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(xOffset, 0, 0)..scale(scale),
      alignment: Alignment.center,
      child: Opacity(
        opacity: opacity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              grade['num']!,
              style: GoogleFonts.sourceSerif4(
                fontSize: 64,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: isSelected ? _terracotta : _labelColor.withOpacity(0.5),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 16),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    grade['label']!,
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _terracotta,
                    ),
                  ),
                  Text(
                    grade['desc']!,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _labelColor,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
