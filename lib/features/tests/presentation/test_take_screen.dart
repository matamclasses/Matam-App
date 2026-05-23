import 'package:flutter/material.dart';

class TestTakeScreen extends StatefulWidget {
  final String testId;
  final String testTitle;
  final List questions;

  const TestTakeScreen(
      {super.key,
      required this.testId,
      required this.testTitle,
      required this.questions});
  @override
  _TestTakeScreenState createState() => _TestTakeScreenState();
}

class _TestTakeScreenState extends State<TestTakeScreen> {
  int _current = 0;
  final Map<int, int> _answers = {};
  bool _submitted = false;

  int get _score => _answers.entries.where((e) {
        final q = widget.questions[e.key] as Map;
        return e.value == (q['answer_index'] as int);
      }).length;

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _buildResultScreen();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF2F5FA);
    final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final subtitleColor =
        isDark ? const Color(0xFF6B7280) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF1C2333) : const Color(0xFFE5E7EB);
    const accent = Color(0xFF6B4F3A);

    final q = widget.questions[_current] as Map<String, dynamic>;
    final options = (q['options'] as List).cast<String>();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
            icon: Icon(Icons.close_rounded, color: titleColor),
            onPressed: () => Navigator.pop(context)),
        title: Text(widget.testTitle,
            style: TextStyle(
                color: titleColor, fontWeight: FontWeight.w800, fontSize: 17)),
        actions: [
          Center(
              child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text('${_current + 1}/${widget.questions.length}',
                      style: TextStyle(
                          color: subtitleColor, fontWeight: FontWeight.w600)))),
        ],
      ),
      body: Column(children: [
        // Progress bar
        LinearProgressIndicator(
            value: (_current + 1) / widget.questions.length,
            backgroundColor:
                isDark ? const Color(0xFF1C2333) : const Color(0xFFF0E6D8),
            valueColor: const AlwaysStoppedAnimation(accent),
            minHeight: 4),
        Expanded(
            child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 12),
            Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.15 : 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4))
                    ]),
                child: Text('Q${_current + 1}. ${q['question']}',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                        height: 1.5))),
            const SizedBox(height: 20),
            ...List.generate(
                options.length,
                (i) => _buildOption(
                    i, options[i], isDark, cardBg, titleColor, borderColor)),
          ]),
        )),
        // Footer nav
        Container(
          color: cardBg,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Row(children: [
            if (_current > 0)
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => setState(() => _current--),
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          side: const BorderSide(color: accent)),
                      child: const Text('Previous',
                          style: TextStyle(
                              color: accent, fontWeight: FontWeight.w700)))),
            if (_current > 0) const SizedBox(width: 12),
            Expanded(
                child: ElevatedButton(
                    onPressed: _answers.containsKey(_current)
                        ? () {
                            if (_current < widget.questions.length - 1) {
                              setState(() => _current++);
                            } else {
                              setState(() => _submitted = true);
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: isDark
                            ? const Color(0xFF1C2333)
                            : const Color(0xFFE5E7EB),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14))),
                    child: Text(
                        _current < widget.questions.length - 1
                            ? 'Next'
                            : 'Submit',
                        style: const TextStyle(fontWeight: FontWeight.w700)))),
          ]),
        ),
      ]),
    );
  }

  Widget _buildOption(int index, String text, bool isDark, Color cardBg,
      Color titleColor, Color borderColor) {
    final isSelected = _answers[_current] == index;
    final letters = ['A', 'B', 'C', 'D'];
    const accent = Color(0xFF6B4F3A);
    return GestureDetector(
      onTap: () => setState(() => _answers[_current] = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: isSelected ? accent : cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isSelected ? accent : borderColor, width: 1.5),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: accent.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ]
                : []),
        child: Row(children: [
          Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : (isDark
                          ? const Color(0xFF1C2333)
                          : const Color(0xFFF0E6D8)),
                  borderRadius: BorderRadius.circular(10)),
              child: Center(
                  child: Text(letters[index],
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : accent)))),
          const SizedBox(width: 14),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : titleColor))),
        ]),
      ),
    );
  }

  Widget _buildResultScreen() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? const Color(0xFF0D1117) : const Color(0xFFF2F5FA);
    final titleColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final subtitleColor =
        isDark ? const Color(0xFF6B7280) : const Color(0xFF6B7280);

    final pct = (_score / widget.questions.length * 100).round();
    final passed = pct >= 50;
    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
          child: Center(
              child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: passed
                      ? (isDark
                          ? const Color(0xFF6B4F3A).withOpacity(0.2)
                          : const Color(0xFFF0E6D8))
                      : (isDark
                          ? const Color(0xFFDC2626).withOpacity(0.2)
                          : const Color(0xFFFDE8E8))),
              child: Center(
                  child: Text('$pct%',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: passed
                              ? const Color(0xFF6B4F3A)
                              : const Color(0xFFDC2626))))),
          const SizedBox(height: 24),
          Text(passed ? 'Great Job! ðŸŽ‰' : 'Keep Practicing! ðŸ’ª',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: titleColor)),
          const SizedBox(height: 8),
          Text('You scored $_score out of ${widget.questions.length}',
              style: TextStyle(fontSize: 16, color: subtitleColor)),
          const SizedBox(height: 40),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B4F3A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18))),
                  child: const Text('Back to Tests',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)))),
        ]),
      ))),
    );
  }
}
