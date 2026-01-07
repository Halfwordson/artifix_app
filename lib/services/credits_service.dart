import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreditsService {
  static final _db = FirebaseFirestore.instance;

  static Stream<int> streamMyMinutes() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream<int>.empty();
    return _db.doc('users/$uid/credits/default').snapshots().map((snap) {
      final data = snap.data();
      if (data == null) return 0;
      final raw = data['minutes'];
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw) ?? 0;
      return 0;
    });
  }

  static Future<int> getMyMinutes() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 0;
    final snap = await _db.doc('users/$uid/credits/default').get();
    final data = snap.data();
    if (data == null) return 0;
    final raw = data['minutes'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw) ?? 0;
    return 0;
  }
}


