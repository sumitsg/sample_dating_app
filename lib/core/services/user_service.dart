import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ── Get current user profile ─────────────────────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    if (_uid == null) return null;
    final doc = await _db.collection('users').doc(_uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  // ── Stream current user (live updates) ──────────────────────────────────────
  Stream<UserModel?> currentUserStream() {
    if (_uid == null) return Stream.value(null);
    return _db.collection('users').doc(_uid).snapshots().map(
      (doc) => doc.exists ? UserModel.fromFirestore(doc) : null,
    );
  }

  // ── Get any user by ID ───────────────────────────────────────────────────────
  Future<UserModel?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  // ── Update profile fields ────────────────────────────────────────────────────
  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).update({
      ...data,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }

  // ── Save full profile setup (all 10 onboarding steps) ───────────────────────
  Future<void> saveProfileSetup({
    // Step 1
    required String displayName,
    required int age,
    required String gender,
    required String pronoun,
    // Step 2
    required String city,
    required String state,
    required bool showLocation,
    // Step 3
    required String jobTitle,
    required String company,
    required String education,
    required String industry,
    required String incomeRange,
    // Step 5
    required String headline,
    required String bio,
    // Step 6
    required String relationshipGoal,
    required String timeline,
    // Step 7
    required List<String> interests,
    // Step 8
    required String drinking,
    required String smoking,
    required String fitness,
    required String diet,
    required String pets,
    required String sleep,
    required String socialStyle,
    // Step 9
    required List<String> values,
    required String personalityType,
    required String loveLanguage,
    required String conflictStyle,
    // Step 10
    required String prefGender,
    required int prefAgeMin,
    required int prefAgeMax,
    required double maxDistance,
    required List<String> dealbreakers,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).update({
      'displayName':      displayName,
      'age':              age,
      'gender':           gender,
      'pronoun':          pronoun,
      'city':             city,
      'state':            state,
      'showLocation':     showLocation,
      'jobTitle':         jobTitle,
      'company':          company,
      'education':        education,
      'industry':         industry,
      'incomeRange':      incomeRange,
      'headline':         headline,
      'bio':              bio,
      'relationshipGoal': relationshipGoal,
      'timeline':         timeline,
      'interests':        interests,
      'drinking':         drinking,
      'smoking':          smoking,
      'fitness':          fitness,
      'diet':             diet,
      'pets':             pets,
      'sleep':            sleep,
      'socialStyle':      socialStyle,
      'values':           values,
      'personalityType':  personalityType,
      'loveLanguage':     loveLanguage,
      'conflictStyle':    conflictStyle,
      'prefGender':       prefGender,
      'prefAgeMin':       prefAgeMin,
      'prefAgeMax':       prefAgeMax,
      'maxDistance':      maxDistance,
      'dealbreakers':     dealbreakers,
      'profileComplete':  true,
      'lastActive':       FieldValue.serverTimestamp(),
    });
  }

  // ── Upload profile photo ─────────────────────────────────────────────────────
  Future<String> uploadPhoto(File file, int index) async {
    if (_uid == null) throw Exception('Not authenticated');
    final ref = _storage.ref('users/$_uid/photos/photo_$index.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  Future<void> savePhotoUrls(List<String> urls) async {
    await updateProfile({'photoUrls': urls});
  }

  // ── Daily matches ────────────────────────────────────────────────────────────
  // Reads the pre-computed matches Firestore document for today
  Future<List<UserModel>> getDailyMatches() async {
    if (_uid == null) return [];
    final today = _todayKey();

    final matchDoc = await _db
        .collection('matches')
        .doc(_uid)
        .collection('daily')
        .doc(today)
        .get();

    if (!matchDoc.exists) return [];

    final uids = List<String>.from(matchDoc['uids'] ?? []);
    final futures = uids.map(getUserById).toList();
    final results = await Future.wait(futures);
    return results.whereType<UserModel>().toList();
  }

  // ── Like / Pass ──────────────────────────────────────────────────────────────
  Future<bool> likeUser(String targetUid) async {
    if (_uid == null) return false;
    final batch = _db.batch();

    // Record the like
    batch.set(
      _db.collection('likes').doc('${_uid}_$targetUid'),
      {
        'from': _uid,
        'to': targetUid,
        'timestamp': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();

    // Check if it's a mutual match
    final reverseDoc = await _db
        .collection('likes')
        .doc('${targetUid}_$_uid')
        .get();

    if (reverseDoc.exists) {
      // It's a match! Create a conversation
      await _createMatch(targetUid);
      return true; // signals mutual match
    }
    return false;
  }

  Future<void> passUser(String targetUid) async {
    if (_uid == null) return;
    await _db.collection('passes').doc('${_uid}_$targetUid').set({
      'from': _uid,
      'to': targetUid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _createMatch(String otherUid) async {
    final ids = [_uid!, otherUid]..sort();
    final convId = '${ids[0]}_${ids[1]}';
    await _db.collection('conversations').doc(convId).set({
      'participants': ids,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ── Conversations ────────────────────────────────────────────────────────────
  Stream<List<Map<String, dynamic>>> conversationsStream() {
    if (_uid == null) return Stream.value([]);
    return _db
        .collection('conversations')
        .where('participants', arrayContains: _uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  // ── Messages ─────────────────────────────────────────────────────────────────
  Stream<List<Map<String, dynamic>>> messagesStream(String conversationId) {
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    if (_uid == null) return;
    final batch = _db.batch();

    final msgRef = _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc();

    batch.set(msgRef, {
      'senderId': _uid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    batch.update(
      _db.collection('conversations').doc(conversationId),
      {
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': _uid,
      },
    );

    await batch.commit();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────
  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
