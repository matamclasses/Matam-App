import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matam/core/providers/theme_provider.dart';
import 'package:matam/features/splash/splash_screen.dart';
import 'package:matam/features/onboarding/gender_selection_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _isLoading = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Brand colors matching login screen
  static const _terracotta = Color(0xFF964408);
  static const _cream = Color(0xFFFFF8F6);
  static const _cardBg = Colors.white;
  static const _labelColor = Color(0xFF887368);
  static const _fieldBg = Color(0xFFF7ECE8);
  static const _fieldBorder = Color(0xFFEDE8DF);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitSignup() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _snack('Please fill in all fields', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _snack('Passwords do not match', isError: true);
      return;
    }

    if (password.length < 6) {
      _snack('Password must be at least 6 characters long', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(name);
        await FirebaseFirestore.instance.collection('profiles').doc(user.uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      if (mounted) {
        // Navigate to Gender Selection screen after successful signup
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const GenderSelectionScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      _snack(e.message ?? 'Signup failed', isError: true);
    } catch (e) {
      _snack('Sign up failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: GoogleFonts.manrope(
              color: isError ? Colors.white : _terracotta)),
      backgroundColor: isError ? const Color(0xFFBA1A1A) : _fieldBg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Back Button ──────────────────────────────────────────
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: _terracotta),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // ── Brand hero section ────────────────────────────────────
              _buildBrandHero(),

              // ── Signup card ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: _buildSignupCard(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      color: _cream,
      child: Column(
        children: [
          // Logo
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/logo.png',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.school_rounded,
                color: _terracotta,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Matam',
            style: GoogleFonts.sourceSerif4(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF201A18),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your Academic Companion',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: _labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupCard() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF964408).withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Account',
            style: GoogleFonts.sourceSerif4(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF201A18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Join MATAM CLASS today!',
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: _labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),

          // ── Name field ──────────────────────────────────────────────
          _buildFieldLabel('NAME'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _nameController,
            hint: 'Enter your full name',
            keyboardType: TextInputType.name,
            prefixIcon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 20),

          // ── Email field ──────────────────────────────────────────────
          _buildFieldLabel('EMAIL'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _emailController,
            hint: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
          ),
          const SizedBox(height: 20),

          // ── Password field ───────────────────────────────────────────
          _buildFieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          _buildPasswordField(
            controller: _passwordController,
            hint: 'Create a password',
            isObscure: _obscurePassword,
            onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 20),

          // ── Confirm Password field ───────────────────────────────────
          _buildFieldLabel('CONFIRM PASSWORD'),
          const SizedBox(height: 8),
          _buildPasswordField(
            controller: _confirmPasswordController,
            hint: 'Confirm your password',
            isObscure: _obscureConfirmPassword,
            onToggleVisibility: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
          ),
          const SizedBox(height: 32),

          // ── Sign Up button ───────────────────────────────────────────
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: _terracotta))
              : SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _submitSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _terracotta,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sign Up',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 16),

          // ── Back to Login button ───────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _terracotta,
                side: const BorderSide(color: _terracotta, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Already have an account? Sign In',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _terracotta,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: _labelColor,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
    String? prefixAssetIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _fieldBorder, width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: GoogleFonts.manrope(
          color: const Color(0xFF201A18),
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.manrope(
            color: _labelColor,
            fontSize: 14,
          ),
          prefixIcon: prefixAssetIcon != null
              ? Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Image.asset(prefixAssetIcon, width: 20, height: 20, color: _terracotta.withOpacity(0.7)),
                )
              : (prefixIcon != null ? Icon(prefixIcon, color: _terracotta.withOpacity(0.7), size: 20) : null),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool isObscure,
    required VoidCallback onToggleVisibility,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _fieldBorder, width: 1),
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        style: GoogleFonts.manrope(
          color: const Color(0xFF201A18),
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.manrope(
            color: _labelColor,
            fontSize: 14,
          ),
          prefixIcon:
              Icon(Icons.lock_outline_rounded, color: _terracotta.withOpacity(0.7), size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              isObscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: _labelColor,
              size: 20,
            ),
            onPressed: onToggleVisibility,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
