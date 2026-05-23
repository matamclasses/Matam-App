import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:matam/core/services/firebase_service.dart';
import 'package:matam/features/auth/presentation/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('ADMIN PANEL',
            style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 17)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await FirebaseService.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false);
              }
            },
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF6B4F3A),
          unselectedLabelColor: const Color(0xFF9CA3AF),
          indicatorColor: const Color(0xFF6B4F3A),
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.menu_book_rounded), text: 'Chapters'),
            Tab(icon: Icon(Icons.video_library_rounded), text: 'Lessons'),
            Tab(icon: Icon(Icons.quiz_rounded), text: 'Tests'),
            Tab(icon: Icon(Icons.notifications_rounded), text: 'Notify'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ChapterUploadTab(),
          _LessonUploadTab(),
          _TestUploadTab(),
          _NotificationUploadTab(),
        ],
      ),
    );
  }
}

// â”€â”€â”€ TAB 1: UPLOAD CHAPTER â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ChapterUploadTab extends StatefulWidget {
  @override
  _ChapterUploadTabState createState() => _ChapterUploadTabState();
}

class _ChapterUploadTabState extends State<_ChapterUploadTab> {
  final _formKey = GlobalKey<FormState>();
  String _title = '', _description = '', _classLevel = '6', _board = 'BOSEM';
  int _moduleNumber = 1;
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('courses').add({
        'title': _title,
        'description': _description,
        'class_level': _classLevel,
        'board_type': _board,
        'module_number': _moduleNumber,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        _formKey.currentState!.reset();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Chapter published! âœ…'),
            backgroundColor: Color(0xFF6B4F3A)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _sectionCard(
            'Add New Chapter',
            Form(
              key: _formKey,
              child: Column(children: [
                _field('Chapter Title', 'e.g. Rational Numbers',
                    onSaved: (v) => _title = v!),
                const SizedBox(height: 14),
                _field('Description (optional)', 'Brief description...',
                    required: false, onSaved: (v) => _description = v ?? ''),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                      child: _dropdownField(
                          'Class',
                          ['6', '7', '8', '9', '10'],
                          _classLevel,
                          (v) => setState(() => _classLevel = v!))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _dropdownField('Board', ['BOSEM'], _board,
                          (v) => setState(() => _board = v!))),
                ]),
                const SizedBox(height: 14),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Module Number',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151))),
                      Row(children: [
                        IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Color(0xFF6B4F3A)),
                            onPressed: () => setState(() {
                                  if (_moduleNumber > 1) _moduleNumber--;
                                })),
                        Text('$_moduleNumber',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        IconButton(
                            icon: const Icon(Icons.add_circle_outline,
                                color: Color(0xFF6B4F3A)),
                            onPressed: () => setState(() => _moduleNumber++)),
                      ]),
                    ]),
                const SizedBox(height: 20),
                _saveButton('Publish Chapter', _saving, _save),
              ]),
            )),
        const SizedBox(height: 24),
        _ExistingChaptersList(),
      ]),
    );
  }
}

class _ExistingChaptersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Published Chapters',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E))),
      const SizedBox(height: 12),
      StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('courses')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (_, snap) {
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Center(
                  child: Text('No chapters yet',
                      style: TextStyle(color: Color(0xFF9CA3AF))));
            }
            return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3))
                          ]),
                      child: Row(children: [
                        const Icon(Icons.menu_book_rounded,
                            color: Color(0xFF6B4F3A)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(data['title'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(
                                  'Class ${data['class_level']} â€¢ ${data['board_type']} â€¢ Module ${data['module_number']}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Color(0xFF9CA3AF))),
                            ])),
                        IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent, size: 20),
                            onPressed: () => FirebaseFirestore.instance
                                .collection('courses')
                                .doc(docs[i].id)
                                .delete()),
                      ]));
                });
          }),
    ]);
  }
}

// â”€â”€â”€ TAB 2: UPLOAD LESSON â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _LessonUploadTab extends StatefulWidget {
  @override
  _LessonUploadTabState createState() => _LessonUploadTabState();
}

class _LessonUploadTabState extends State<_LessonUploadTab> {
  final _formKey = GlobalKey<FormState>();
  String _courseId = '', _title = '', _videoUrl = '', _duration = '';
  int _order = 1;
  bool _isLive = false, _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('lessons').add({
        'course_id': _courseId,
        'title': _title,
        'video_url': _videoUrl,
        'duration': _duration,
        'order': _order,
        'is_live': _isLive,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        _formKey.currentState!.reset();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Lesson published! âœ…'),
            backgroundColor: Color(0xFF6B4F3A)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: _sectionCard(
          'Add New Lesson',
          Form(
            key: _formKey,
            child: Column(children: [
              // Course ID picker from existing courses
              StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('courses')
                      .snapshots(),
                  builder: (_, snap) {
                    final docs = snap.data?.docs ?? [];
                    final items = docs.map((d) {
                      final data = d.data() as Map<String, dynamic>;
                      return DropdownMenuItem(
                          value: d.id,
                          child: Text(
                              '${data['title']} (Cl.${data['class_level']})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)));
                    }).toList();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE5E7EB))),
                      child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                        hint: const Text('Select Chapter',
                            style: TextStyle(color: Color(0xFF9CA3AF))),
                        value: _courseId.isEmpty ? null : _courseId,
                        isExpanded: true,
                        items: items,
                        onChanged: (v) => setState(() => _courseId = v ?? ''),
                      )),
                    );
                  }),
              const SizedBox(height: 14),
              _field('Lesson Title', 'e.g. Introduction to Fractions',
                  onSaved: (v) => _title = v!),
              const SizedBox(height: 14),
              _field('Video URL', 'https://...',
                  onSaved: (v) => _videoUrl = v!),
              const SizedBox(height: 14),
              _field('Duration (optional)', 'e.g. 12:30',
                  required: false, onSaved: (v) => _duration = v ?? ''),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Order',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Row(children: [
                  IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Color(0xFF6B4F3A)),
                      onPressed: () => setState(() {
                            if (_order > 1) _order--;
                          })),
                  Text('$_order',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: Color(0xFF6B4F3A)),
                      onPressed: () => setState(() => _order++)),
                ]),
              ]),
              SwitchListTile(
                  title: const Text('Is Live Class?',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  activeThumbColor: const Color(0xFFDC2626),
                  value: _isLive,
                  onChanged: (v) => setState(() => _isLive = v),
                  contentPadding: EdgeInsets.zero),
              const SizedBox(height: 16),
              _saveButton('Publish Lesson', _saving, _save),
            ]),
          )),
    );
  }
}

// â”€â”€â”€ TAB 3: UPLOAD TEST â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TestUploadTab extends StatefulWidget {
  @override
  _TestUploadTabState createState() => _TestUploadTabState();
}

class _TestUploadTabState extends State<_TestUploadTab> {
  String _courseId = '',
      _title = '',
      _classLevel = '6',
      _board = 'BOSEM',
      _difficulty = 'Medium';
  final List<Map<String, dynamic>> _questions = [];
  bool _saving = false;

  void _addQuestion() {
    setState(() => _questions.add({
          'question': '',
          'options': ['', '', '', ''],
          'answer_index': 0
        }));
  }

  Future<void> _save() async {
    if (_title.isEmpty || _questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Add a title and at least one question')));
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('tests').add({
        'course_id': _courseId,
        'title': _title,
        'class_level': _classLevel,
        'board_type': _board,
        'difficulty': _difficulty,
        'questions': _questions,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        setState(() {
          _questions.clear();
          _title = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Test published! âœ…'),
            backgroundColor: Color(0xFF6B4F3A)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _sectionCard(
            'Create Test',
            Column(children: [
              TextField(
                  onChanged: (v) => _title = v,
                  decoration:
                      _inputDecoration('Test Title', 'e.g. Chapter 3 Quiz')),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: _dropdownField('Class', ['6', '7', '8', '9', '10'],
                        _classLevel, (v) => setState(() => _classLevel = v!))),
                const SizedBox(width: 12),
                Expanded(
                    child: _dropdownField('Board', ['BOSEM'], _board,
                        (v) => setState(() => _board = v!))),
              ]),
              const SizedBox(height: 14),
              _dropdownField('Difficulty', ['Easy', 'Medium', 'Hard'],
                  _difficulty, (v) => setState(() => _difficulty = v!)),
              const SizedBox(height: 20),
              ..._questions
                  .asMap()
                  .entries
                  .map((e) => _buildQuestionEditor(e.key, e.value)),
              OutlinedButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add, color: Color(0xFF7C3AED)),
                  label: const Text('Add Question',
                      style: TextStyle(
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      side: const BorderSide(color: Color(0xFF7C3AED)))),
              const SizedBox(height: 16),
              _saveButton('Publish Test', _saving, _save),
            ])),
      ]),
    );
  }

  Widget _buildQuestionEditor(int qi, Map<String, dynamic> q) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: const Color(0xFFF9F5FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Q${qi + 1}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: Color(0xFF7C3AED))),
          IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent, size: 18),
              onPressed: () => setState(() => _questions.removeAt(qi))),
        ]),
        TextField(
            onChanged: (v) => q['question'] = v,
            decoration:
                _inputDecoration('Question', 'Type your question here...'),
            maxLines: 2),
        const SizedBox(height: 10),
        ...List.generate(
            4,
            (oi) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Radio<int>(
                        value: oi,
                        groupValue: q['answer_index'],
                        activeColor: const Color(0xFF6B4F3A),
                        onChanged: (v) =>
                            setState(() => q['answer_index'] = v!)),
                    Expanded(
                        child: TextField(
                            onChanged: (v) => (q['options'] as List)[oi] = v,
                            decoration: _inputDecoration(
                                'Option ${['A', 'B', 'C', 'D'][oi]}', ''))),
                  ]),
                )),
        const Text('â— Select the correct answer using the radio button',
            style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
      ]),
    );
  }
}

// â”€â”€â”€ TAB 4: SEND NOTIFICATIONS â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _NotificationUploadTab extends StatefulWidget {
  @override
  _NotificationUploadTabState createState() => _NotificationUploadTabState();
}

class _NotificationUploadTabState extends State<_NotificationUploadTab> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please fill in both title and message')));
      return;
    }
    setState(() => _sending = true);
    try {
      await FirebaseService.sendGlobalNotification(
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
      );
      if (mounted) {
        _titleCtrl.clear();
        _bodyCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Notification sent to all users! âœ…'),
            backgroundColor: Color(0xFF6B4F3A)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _sectionCard(
            'Send Notification to All Users',
            Column(children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: _inputDecoration(
                    'Notification Title', 'e.g. New Chapter Released!'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bodyCtrl,
                decoration: _inputDecoration('Notification Message',
                    'e.g. Check out the new chapter on Algebra...'),
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              _saveButton('Send to All Users ðŸ””', _sending, _send),
            ])),
        const SizedBox(height: 24),
        // History of sent notifications
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sent Notifications',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('global_notifications')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (_, snap) {
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                      child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No notifications sent yet',
                        style: TextStyle(color: Color(0xFF9CA3AF))),
                  ));
                }
                return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      final createdAt =
                          (data['createdAt'] as Timestamp?)?.toDate();
                      final timeStr = createdAt != null
                          ? '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}'
                          : '';
                      return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3))
                              ]),
                          child: Row(children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF6B4F3A).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.campaign_rounded,
                                  color: Color(0xFF6B4F3A), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(data['title'] ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(data['body'] ?? '',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280)),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                  if (timeStr.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(timeStr,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF9CA3AF))),
                                  ],
                                ])),
                            IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent, size: 20),
                                onPressed: () => FirebaseFirestore.instance
                                    .collection('global_notifications')
                                    .doc(docs[i].id)
                                    .delete()),
                          ]));
                    });
              }),
        ]),
      ]),
    );
  }
}

// â”€â”€â”€ SHARED HELPERS â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
Widget _sectionCard(String title, Widget child) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E))),
      const SizedBox(height: 18),
      child,
    ]),
  );
}

Widget _field(String label, String hint,
    {bool required = true, required Function(String?) onSaved}) {
  return TextFormField(
    decoration: _inputDecoration(label, hint),
    validator: required ? (v) => v!.isEmpty ? 'Required' : null : null,
    onSaved: onSaved,
  );
}

InputDecoration _inputDecoration(String label, String hint) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle:
        const TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600),
    filled: true,
    fillColor: const Color(0xFFF9FAFB),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6B4F3A), width: 1.5)),
  );
}

Widget _dropdownField(String label, List<String> items, String value,
    Function(String?) onChange) {
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label,
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280))),
    const SizedBox(height: 6),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB))),
      child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChange,
      )),
    ),
  ]);
}

Widget _saveButton(String label, bool saving, VoidCallback onTap) {
  return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: saving ? null : onTap,
        style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6B4F3A),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFE5E7EB),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14))),
        child: saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ));
}
