import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:matam/core/providers/theme_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // â”€â”€â”€ State â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final _nameController = TextEditingController();
  String? _selectedClass;
  String? _selectedBoard;
  String? _gender;

  // Original values to detect changes
  String _originalClass = '';
  String _originalBoard = '';

  bool _isLoading = true;
  bool _isSaving = false;

  static const _classes = ['6', '7', '8', '9', '10'];
  static const _boards = ['BOSEM', 'CBSE', 'ICSE'];
  static const accent = Color(0xFF964408);

  static const _boardSubtitles = {
    'BOSEM': 'Board of Secondary Education, Manipur',
    'CBSE': 'Central Board of Secondary Education',
    'ICSE': 'Indian Certificate of Secondary Education',
  };
  static const _boardColors = {
    'BOSEM': Color(0xFF964408),
    'CBSE': Color(0xFF1D4ED8),
    'ICSE': Color(0xFF059669),
  };
  static const _boardIcons = {
    'BOSEM': Icons.language_rounded,
    'CBSE': Icons.account_balance_rounded,
    'ICSE': Icons.school_rounded,
  };

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc =
        await FirebaseFirestore.instance.collection('profiles').doc(uid).get();
    if (doc.exists && mounted) {
      final data = doc.data()!;
      final name = data['name'] ??
          data['fullName'] ??
          FirebaseAuth.instance.currentUser?.email?.split('@')[0] ??
          '';
      setState(() {
        _nameController.text = name;
        _selectedClass = data['class'];
        _selectedBoard = data['board'];
        _gender = data['gender'];
        _originalClass = data['class'] ?? '';
        _originalBoard = data['board'] ?? '';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  bool get _classOrBoardChanged =>
      _selectedClass != _originalClass || _selectedBoard != _originalBoard;

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Please enter your name');
      return;
    }
    if (_selectedClass == null || _selectedBoard == null) {
      _showSnack('Please select class and board');
      return;
    }

    // If class or board changed, show confirmation dialog first
    if (_classOrBoardChanged) {
      final confirmed = await _showSubscriptionWarningDialog();
      if (!confirmed) return;
    }

    setState(() => _isSaving = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw 'Not logged in';

      final Map<String, dynamic> updates = {
        'name': name,
        'fullName': name,
        'username': name.split(' ')[0],
        'class': _selectedClass,
        'board': _selectedBoard,
        'gender': _gender,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Reset subscription if class/board changed
      if (_classOrBoardChanged) {
        updates['subscription'] = {
          'status': 'inactive',
          'plan': 'Free Plan',
          'expiry_date': null,
          'reset_reason': 'class_board_change',
          'reset_at': FieldValue.serverTimestamp(),
        };
        updates['last_watched'] = null;
      }

      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(uid)
          .set(updates, SetOptions(merge: true));

      if (mounted) {
        _showSnack(
          _classOrBoardChanged
              ? 'Profile updated! Content reloaded for Class $_selectedClass · $_selectedBoard'
              : 'Profile updated successfully!',
          isSuccess: true,
        );
        // Pop with `true` so HomeScreen knows to reload
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _showSnack('Error saving profile: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool> _showSubscriptionWarningDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark =
            Provider.of<ThemeProvider>(ctx, listen: false).themeMode ==
                ThemeMode.dark;
        final cardBg = isDark ? const Color(0xFF1C2333) : Colors.white;
        final textColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
        final subtitleColor =
            isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

        return Dialog(
          backgroundColor: cardBg,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: Colors.orange, size: 36),
                ),
                const SizedBox(height: 18),
                Text(
                  'Subscription Reset',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Changing your Class or Board will reset your current subscription to Free.\n\nYou will need to subscribe again for the new class/board.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: subtitleColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF2D3748)
                                  : const Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text('Cancel',
                            style: TextStyle(
                                color: subtitleColor,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Confirm',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess
                  ? Icons.check_circle_rounded
                  : Icons.error_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isSuccess ? const Color(0xFF6B4F3A) : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool isUpdating = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark =
                Provider.of<ThemeProvider>(context, listen: false).themeMode ==
                    ThemeMode.dark;
            final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
            final textColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
            final subtitleColor =
                isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Change Password',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Current Password
                    _buildPasswordField(
                      controller: currentPassCtrl,
                      label: 'Current Password',
                      obscureText: obscureCurrent,
                      onToggle: () =>
                          setModalState(() => obscureCurrent = !obscureCurrent),
                      isDark: isDark,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                    const SizedBox(height: 16),

                    // New Password
                    _buildPasswordField(
                      controller: newPassCtrl,
                      label: 'New Password',
                      obscureText: obscureNew,
                      onToggle: () =>
                          setModalState(() => obscureNew = !obscureNew),
                      isDark: isDark,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                    const SizedBox(height: 16),

                    // Confirm New Password
                    _buildPasswordField(
                      controller: confirmPassCtrl,
                      label: 'Confirm New Password',
                      obscureText: obscureConfirm,
                      onToggle: () =>
                          setModalState(() => obscureConfirm = !obscureConfirm),
                      textInputAction: TextInputAction.done,
                      isDark: isDark,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                    ),
                    const SizedBox(height: 32),

                    // Actions
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isUpdating
                            ? null
                            : () async {
                                final currentPass = currentPassCtrl.text;
                                final newPass = newPassCtrl.text;
                                final confirmPass = confirmPassCtrl.text;

                                if (currentPass.isEmpty ||
                                    newPass.isEmpty ||
                                    confirmPass.isEmpty) {
                                  _showSnack('Please fill all fields');
                                  return;
                                }

                                if (newPass != confirmPass) {
                                  _showSnack('New passwords do not match');
                                  return;
                                }

                                if (newPass.length < 6) {
                                  _showSnack(
                                      'Password must be at least 6 characters');
                                  return;
                                }

                                setModalState(() => isUpdating = true);

                                try {
                                  final user =
                                      FirebaseAuth.instance.currentUser;
                                  if (user != null && user.email != null) {
                                    // Re-authenticate
                                    final cred = EmailAuthProvider.credential(
                                      email: user.email!,
                                      password: currentPass,
                                    );
                                    await user
                                        .reauthenticateWithCredential(cred);

                                    // Update Password
                                    await user.updatePassword(newPass);

                                    if (mounted) {
                                      Navigator.pop(ctx);
                                      _showSnack(
                                        'Password updated successfully',
                                        isSuccess: true,
                                      );
                                    }
                                  }
                                } on FirebaseException catch (e) {
                                  String msg = 'An error occurred';
                                  if (e.code == 'wrong-password') {
                                    msg = 'Incorrect current password';
                                  } else if (e.code == 'weak-password') {
                                    msg = 'The new password is too weak.';
                                  } else if (e.code ==
                                      'requires-recent-login') {
                                    msg = 'Please re-login to change password.';
                                  }
                                  _showSnack(msg);
                                } catch (e) {
                                  _showSnack('Error updating password');
                                } finally {
                                  if (mounted) {
                                    setModalState(() => isUpdating = false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: isUpdating
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Update Password',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggle,
    required bool isDark,
    required Color textColor,
    required Color subtitleColor,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label, subtitleColor),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          textInputAction: textInputAction,
          style: GoogleFonts.manrope(color: textColor, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'Enter $label'.toLowerCase(),
            hintStyle: GoogleFonts.manrope(color: subtitleColor, fontSize: 14),
            prefixIcon:
                const Icon(Icons.lock_outline_rounded, color: accent, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: subtitleColor,
                size: 20,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor:
                isDark ? const Color(0xFF0D1117) : const Color(0xFFFAF8F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        final isDark = themeProvider.themeMode == ThemeMode.dark;
        final bg = isDark ? const Color(0xFF0D1117) : const Color(0xFFFAF8F5);
        final cardBg =
            isDark ? const Color(0xFF161B22) : const Color(0xFFF7ECE8);
        final borderColor =
            isDark ? const Color(0xFF1C2333) : const Color(0xFFE9DFD5);
        final textColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
        final subtitleColor =
            isDark ? const Color(0xFF6B7280) : const Color(0xFF964408).withOpacity(0.6);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: textColor),
              ),
            ),
            title: Text(
              'Edit Profile',
              style: GoogleFonts.sourceSerif4(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            centerTitle: true,
            actions: [
              if (!_isLoading)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: GestureDetector(
                    onTap: _isSaving ? null : _save,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Save',
                              style: GoogleFonts.manrope(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: accent),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar
                      Center(
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: _gender == 'Male' || _gender == 'Female' ? Colors.white : const Color(0xFFF7ECE8),
                            borderRadius: BorderRadius.circular(32),
                            image: _gender == 'Male' || _gender == 'Female' ? DecorationImage(
                              image: AssetImage(_gender == 'Male' ? 'assets/images/male_avatar.png' : 'assets/images/female_avatar.png'),
                              fit: BoxFit.cover,
                            ) : null,
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: _gender == 'Male' || _gender == 'Female' ? null : Center(
                            child: Text(
                              _nameController.text.isNotEmpty
                                  ? _nameController.text[0].toUpperCase()
                                  : 'S',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // â”€â”€ Section: Personal Info â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      _sectionHeader('Personal Info', textColor, Icons.person_rounded),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Full Name', subtitleColor),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _nameController,
                                onChanged: (_) => setState(() {}),
                                style: GoogleFonts.manrope(
                                    color: textColor,
                                    fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  hintText: 'Enter your full name',
                                  hintStyle: GoogleFonts.manrope(
                                      color: subtitleColor, fontSize: 14),
                                  prefixIcon: const Icon(Icons.person_outline_rounded,
                                      color: accent, size: 20),
                                  filled: true,
                                  fillColor: isDark
                                      ? const Color(0xFF0D1117)
                                      : const Color(0xFFFAF8F5).withOpacity(0.5),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                ),
                              ),
                              const SizedBox(height: 24),
                              _fieldLabel('Gender', subtitleColor),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildGenderOption('Male', Icons.male_rounded, isDark),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildGenderOption('Female', Icons.female_rounded, isDark),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // â”€â”€ Section: Academic Info â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      _sectionHeader('Academic Info', textColor, Icons.menu_book_rounded),
                      const SizedBox(height: 12),
                      // Warning if class/board changed
                      if (_classOrBoardChanged)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: Colors.orange.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  color: Colors.orange, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Changing Class or Board will reset your subscription to Free.',
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.orange[200]
                                        : Colors.orange[800],
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            // Class picker
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel('Class', subtitleColor),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: _classes.map((cls) {
                                      final isSelected = _selectedClass == cls;
                                      return GestureDetector(
                                        onTap: () => setState(
                                            () => _selectedClass = cls),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                              milliseconds: 200),
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? accent
                                                : (isDark
                                                    ? const Color(0xFF0D1117)
                                                    : const Color(0xFFFAF8F5)),
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                              color: isSelected
                                                  ? accent
                                                  : borderColor,
                                              width: isSelected ? 2 : 1,
                                            ),
                                            boxShadow: isSelected ? [
                                              BoxShadow(
                                                color: accent.withOpacity(0.3),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              )
                                            ] : [],
                                          ),
                                          child: Center(
                                            child: Text(
                                              cls,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: isSelected
                                                    ? Colors.white
                                                    : subtitleColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Board picker
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.account_balance_rounded, color: subtitleColor, size: 14),
                                      const SizedBox(width: 6),
                                      Text('BOARD', style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: subtitleColor, letterSpacing: 0.8)),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Column(
                                    children: _boards.map((board) {
                                      final isSelected = _selectedBoard == board;
                                      final boardColor = _boardColors[board] ?? accent;
                                      final boardIcon = _boardIcons[board] ?? Icons.school_rounded;
                                      final boardSubtitle = _boardSubtitles[board] ?? '';
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 12),
                                        child: GestureDetector(
                                          onTap: () => setState(() => _selectedBoard = board),
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? boardColor.withOpacity(isDark ? 0.18 : 0.07)
                                                  : (isDark ? const Color(0xFF0D1117) : const Color(0xFFFAF8F5)),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                                color: isSelected ? boardColor : borderColor,
                                                width: isSelected ? 2 : 1,
                                              ),
                                              boxShadow: isSelected ? [
                                                BoxShadow(
                                                  color: boardColor.withOpacity(0.18),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                )
                                              ] : [],
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 44,
                                                  height: 44,
                                                  decoration: BoxDecoration(
                                                    color: boardColor.withOpacity(0.12),
                                                    borderRadius: BorderRadius.circular(14),
                                                  ),
                                                  child: Icon(boardIcon, color: boardColor, size: 22),
                                                ),
                                                const SizedBox(width: 14),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        board,
                                                        style: GoogleFonts.manrope(
                                                          fontSize: 15,
                                                          fontWeight: FontWeight.w800,
                                                          color: isSelected ? boardColor : textColor,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        boardSubtitle,
                                                        style: GoogleFonts.manrope(
                                                          fontSize: 11,
                                                          color: subtitleColor,
                                                          height: 1.3,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                AnimatedContainer(
                                                  duration: const Duration(milliseconds: 200),
                                                  width: 22,
                                                  height: 22,
                                                  decoration: BoxDecoration(
                                                    color: isSelected ? boardColor : Colors.transparent,
                                                    border: Border.all(
                                                      color: isSelected ? boardColor : borderColor,
                                                      width: 1.5,
                                                    ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: isSelected
                                                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                                                      : null,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // â”€â”€ Current selection summary â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      if (_selectedClass != null && _selectedBoard != null)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: accent.withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.school_rounded,
                                  color: accent, size: 22),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'Class $_selectedClass  ·  $_selectedBoard',
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF964408),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (_classOrBoardChanged)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Changed',
                                    style: GoogleFonts.manrope(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 24),

                      // â”€â”€ Section: Security â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      _sectionHeader('Security', textColor, Icons.shield_rounded),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _showChangePasswordDialog,
                            borderRadius: BorderRadius.circular(32),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: accent.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.lock_rounded,
                                        color: accent, size: 20),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Change Password',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: textColor,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Update your account password',
                                          style: GoogleFonts.manrope(
                                            fontSize: 12,
                                            color: subtitleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right_rounded,
                                      color: subtitleColor, size: 24),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Save button (bottom)
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: accent.withOpacity(0.5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32)),
                            shadowColor: accent.withOpacity(0.4),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5),
                                )
                              : Text(
                                  'Save Profile',
                                  style: GoogleFonts.manrope(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
        );
      },
    );
  }


  Widget _sectionHeader(String title, Color textColor, [IconData? icon]) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 16, color: accent),
            ),
            const SizedBox(width: 12),
          ],
          Text(
            title,
            style: GoogleFonts.sourceSerif4(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, Color color) {
    return Text(
      label,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildGenderOption(String gender, IconData icon, bool isDark) {
    final isSelected = _gender == gender;
    final activeBg = const Color(0xFF964408);
    final inactiveBg = isDark ? const Color(0xFF0D1117) : const Color(0xFFFAF8F5).withOpacity(0.5);
    final activeText = Colors.white;
    final inactiveText = isDark ? Colors.white : const Color(0xFF1C1C2E);

    return GestureDetector(
      onTap: () => setState(() => _gender = gender),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : inactiveBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? activeBg : (isDark ? Colors.transparent : Colors.black12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? activeText : inactiveText.withOpacity(0.5), size: 20),
            const SizedBox(width: 8),
            Text(
              gender,
              style: GoogleFonts.manrope(
                color: isSelected ? activeText : inactiveText,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
