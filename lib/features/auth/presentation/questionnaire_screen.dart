import 'package:flutter/material.dart';
import 'package:matam/core/services/firebase_service.dart';
import 'package:matam/features/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuestionnaireScreen extends StatefulWidget {
  final String fullName;
  final String? selectedClass;
  const QuestionnaireScreen({
    super.key,
    required this.fullName,
    this.selectedClass,
  });

  @override
  _QuestionnaireScreenState createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  String? _selectedBoard;
  String? _selectedClass;
  bool? _fearsMath;
  bool? _weakInMath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill class if passed from sign-up screen
    _selectedClass = widget.selectedClass;
  }

  Future<void> _submit() async {
    if (_selectedBoard == null || _selectedClass == null || _fearsMath == null || _weakInMath == null) {
      _snack('Please answer all the questions to continue!', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseService.saveUserProfile(
        fullName: widget.fullName,
        boardType: _selectedBoard!,
        classLevel: _selectedClass!,
        fearsMath: _fearsMath,
        weakInMath: _weakInMath,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasRegistered', true);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SplashScreen()),
        );
      }
    } catch (e) {
      _snack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface)),
      backgroundColor: isError ? theme.colorScheme.error : theme.colorScheme.surfaceContainerHighest,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('Tell us about yourself',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle(textTheme, '1. Select Your Board'),
              Row(
                children: [
                  Expanded(child: _buildChoiceChip('BOSEM', _selectedBoard == 'BOSEM', (v) => setState(() => _selectedBoard = v ? 'BOSEM' : null))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildChoiceChip('CBSE', _selectedBoard == 'CBSE', (v) => setState(() => _selectedBoard = v ? 'CBSE' : null))),
                ],
              ),
              const SizedBox(height: 32),

              _buildSectionTitle(textTheme, '2. Select Your Class'),
              Row(
                children: [
                  Expanded(child: _buildChoiceChip('Class 9', _selectedClass == 'Class 9', (v) => setState(() => _selectedClass = v ? 'Class 9' : null))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildChoiceChip('Class 10', _selectedClass == 'Class 10', (v) => setState(() => _selectedClass = v ? 'Class 10' : null))),
                ],
              ),
              const SizedBox(height: 32),

              _buildSectionTitle(textTheme, '3. Do you fear Maths?'),
              Row(
                children: [
                  Expanded(child: _buildChoiceChip('Yes', _fearsMath == true, (v) => setState(() => _fearsMath = v ? true : null))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildChoiceChip('No', _fearsMath == false, (v) => setState(() => _fearsMath = v ? false : null))),
                ],
              ),
              const SizedBox(height: 32),

              _buildSectionTitle(textTheme, '4. Are you weak in Maths?'),
              Row(
                children: [
                  Expanded(child: _buildChoiceChip('Yes', _weakInMath == true, (v) => setState(() => _weakInMath = v ? true : null))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildChoiceChip('No', _weakInMath == false, (v) => setState(() => _weakInMath = v ? false : null))),
                ],
              ),
              const SizedBox(height: 48),

              _isLoading
                  ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
                  : Container(
                      height: 64, // lg button shape size
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        gradient: LinearGradient(
                          colors: [colorScheme.primary, colorScheme.primaryContainer],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Text(
                          'Complete Profile',
                          style: textTheme.titleMedium?.copyWith(
                            color: theme.brightness == Brightness.dark 
                                ? colorScheme.surface 
                                : colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(TextTheme textTheme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool isSelected, ValueChanged<bool> onSelected) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(
        color: isSelected ? colorScheme.onPrimary : colorScheme.secondary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      selected: isSelected,
      onSelected: onSelected,
      showCheckmark: false,
      backgroundColor: colorScheme.surfaceContainerHighest,
      selectedColor: colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          width: 0, 
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
    );
  }
}
