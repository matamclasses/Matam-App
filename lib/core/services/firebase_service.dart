import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseService {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;
  static final FirebaseStorage storage = FirebaseStorage.instance;

  static User? get currentUser => auth.currentUser;

  // â”€â”€â”€ AUTH â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  static Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // The user canceled the sign-in

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await auth.signInWithCredential(credential);
  }

  static Future<void> signOut() => auth.signOut();

  // â”€â”€â”€ PROFILE â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> saveUserProfile({
    String? fullName,
    required String classLevel,
    required String boardType,
    String? gender,
    bool? fearsMath,
    bool? weakInMath,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw 'User not logged in';
    final name = fullName ?? currentUser?.displayName ?? currentUser?.email?.split('@')[0] ?? 'Student';
    await firestore.collection('profiles').doc(uid).set({
      'id': uid,
      'fullName': name,
      'username': name.split(' ')[0],
      'email': currentUser?.email,
      'class': classLevel,
      'board': boardType,
      'gender': gender ?? 'Not specified',
      'fearsMath': fearsMath,
      'weakInMath': weakInMath,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<DocumentSnapshot?> getUserProfile() async {
    final uid = currentUser?.uid;
    if (uid == null) return null;
    return firestore.collection('profiles').doc(uid).get();
  }

  // â”€â”€â”€ CONTENT (with class+board filter) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<List<Map<String, dynamic>>> getFilteredCourses() async {
    final profileSnap = await getUserProfile();
    if (profileSnap == null || !profileSnap.exists) throw 'Profile not set up';

    final data = profileSnap.data() as Map<String, dynamic>;
    final classLevel = data['class'];
    final board = data['board'];

    final snap = await firestore
        .collection('courses')
        .where('class_level', isEqualTo: classLevel)
        .where('board_type', isEqualTo: board)
        .get();

    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  static Stream<DocumentSnapshot> getHeroVideoStream() {
    return firestore.collection('settings').doc('hero_video').snapshots();
  }

  // â”€â”€â”€ OFFLINE VIDEO DOWNLOAD â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<String> downloadVideo(String videoUrl, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final savePath = '${dir.path}/matam_secure_downloads/$fileName.mp4';
    final file = File(savePath);
    if (!file.existsSync()) {
      await file.parent.create(recursive: true);
      await Dio().download(videoUrl, savePath);
    }
    return savePath;
  }

  // â”€â”€â”€ ADMIN: UPLOAD LESSON â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<String> uploadFile(String localPath, String storagePath) async {
    final ref = storage.ref(storagePath);
    await ref.putFile(File(localPath));
    return await ref.getDownloadURL();
  }

  static Future<void> addLesson({
    required String courseId,
    required String chapterName,
    required String videoUrl,
    required bool isLive,
  }) async {
    await firestore.collection('lessons').add({
      'course_id': courseId,
      'chapter_name': chapterName,
      'video_url': videoUrl,
      'is_live': isLive,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // â”€â”€â”€ ADMIN: SUBSCRIPTIONS â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Stream<QuerySnapshot> subscriptionsStream() {
    return firestore.collection('subscriptions').snapshots();
  }

  static Future<void> toggleSubscription(String docId, String newStatus) {
    return firestore
        .collection('subscriptions')
        .doc(docId)
        .update({'status': newStatus});
  }

  // â”€â”€â”€ NOTIFICATIONS â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Add a notification to a specific user's sub-collection
  static Future<void> addNotification({
    required String uid,
    required String title,
    required String body,
    String type = 'system',
  }) async {
    await firestore
        .collection('profiles')
        .doc(uid)
        .collection('notifications')
        .add({
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream current user's notifications merged with global admin broadcasts.
  /// Combines profiles/{uid}/notifications + global_notifications, sorted newest-first.
  static Stream<List<DocumentSnapshot>>? getNotificationsStream() {
    final uid = currentUser?.uid;
    if (uid == null) return null;

    final controller = StreamController<List<DocumentSnapshot>>.broadcast();
    List<DocumentSnapshot> personal = [];
    List<DocumentSnapshot> global  = [];

    void emit() {
      final combined = [...personal, ...global]..sort((a, b) {
          final aT = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
          final bT = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
          if (aT == null && bT == null) return 0;
          if (aT == null) return 1;
          if (bT == null) return -1;
          return bT.compareTo(aT);
        });
      if (!controller.isClosed) controller.add(combined);
    }

    final sub1 = firestore
        .collection('profiles')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((s) { personal = s.docs; emit(); },
            onError: (_) {/* ignore rule errors gracefully */});

    final sub2 = firestore
        .collection('global_notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((s) { global = s.docs; emit(); },
            onError: (_) {});

    controller.onCancel = () {
      sub1.cancel();
      sub2.cancel();
    };
    return controller.stream;
  }

  /// Mark a single notification as read
  static Future<void> markNotificationRead(String notifId) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await firestore
        .collection('profiles')
        .doc(uid)
        .collection('notifications')
        .doc(notifId)
        .update({'isRead': true});
  }

  /// Send a notification to ALL users (admin broadcast)
  static Future<void> sendGlobalNotification({
    required String title,
    required String body,
  }) async {
    final allProfiles = await firestore.collection('profiles').get();
    final batch = firestore.batch();

    for (final profileDoc in allProfiles.docs) {
      final notifRef = firestore
          .collection('profiles')
          .doc(profileDoc.id)
          .collection('notifications')
          .doc(); // auto-id
      batch.set(notifRef, {
        'title': title,
        'body': body,
        'type': 'admin',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();

    // Also save to global_notifications for admin history
    await firestore.collection('global_notifications').add({
      'title': title,
      'body': body,
      'sentBy': currentUser?.uid ?? 'unknown',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
