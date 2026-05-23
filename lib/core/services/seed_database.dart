import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

Future<void> seedFirebaseDatabase(BuildContext context) async {
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Seeding database... Please wait.'),
          duration: Duration(seconds: 2)),
    );

    final firestore = FirebaseFirestore.instance;

    // 1. Delete existing chapters and their topics
    final chaptersSnap = await firestore.collection('chapters').get();

    for (var doc in chaptersSnap.docs) {
      // Delete subcollection topics (legacy cleanup)
      final topicsSnap = await doc.reference.collection('topics').get();
      for (var topicDoc in topicsSnap.docs) {
        await topicDoc.reference.delete();
      }
      // Delete chapter
      await doc.reference.delete();
    }

    // 2. Add new chapters data
    final newChapters = [
      {
        'name': 'Rational Numbers',
        'order': 1,
        'description': 'Properties, representations, and operations',
        'class_level': '8',
        'basics_videos': [],
        'concepts_videos': [],
        'exercise_videos': [],
      },
      {
        'name': 'Linear Equations in One Variable',
        'order': 2,
        'description': 'Solving algebraic equations',
        'class_level': '8',
        'basics_videos': [],
        'concepts_videos': [],
        'exercise_videos': [],
      },
      {
        'name': 'Understanding Quadrilaterals',
        'order': 3,
        'description': 'Polygons and their properties',
        'class_level': '8',
        'basics_videos': [],
        'concepts_videos': [],
        'exercise_videos': [],
      }
    ];

    for (var chapterToSave in newChapters) {
      await firestore.collection('chapters').add(chapterToSave);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Database seed successful! You can now view Chapters.'),
          backgroundColor: Color(0xFF6B4F3A)),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
    );
  }
}
