import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/call_session.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:artifix_app/config/app_config.dart';

class CallSessionService {
  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col => _db.collection('callSessions');
  static CollectionReference<CallSession> get _colTyped => _col.withConverter<CallSession>(
        fromFirestore: (snap, _) => CallSession.fromMap(snap.data(), id: snap.id),
        toFirestore: (s, _) => s.toMap(),
      );

  static Future<String> createStart({required String expertId, String? expertName, String? callerUid}) async {
    final ref = await _colTyped.add(CallSession(
      expertId: expertId,
      expertName: expertName,
      callerUid: callerUid,
      startedAt: DateTime.now(),
      status: 'started',
    ));
    await ref.update({'startedAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  static Future<void> endSession(String id) async {
    await _col.doc(id).update({
      'endedAt': FieldValue.serverTimestamp(),
      'status': 'ended',
    });
    // durationSec sätts inte exakt här då serverTimestamp kommer senare; valfritt att köra en Cloud Function för att backfill:a
  }

  static Future<void> endSessionWithDuration({
    required String id,
    required DateTime startedAt,
  }) async {
    final seconds = DateTime.now().difference(startedAt).inSeconds;
    await _col.doc(id).update({
      'endedAt': FieldValue.serverTimestamp(),
      'status': 'ended',
      'durationSec': seconds,
    });
    // Kreditering: avrunda uppåt till hela minuter och debitera via HTTPS-funktion
    final minutes = ((seconds / 60).ceil()).clamp(1, 1 << 31);
    try {
      const funcUrl = AppConfig.decrementCreditsFunctionUrl;
      if (funcUrl.isNotEmpty) {
        final url = Uri.parse(funcUrl);
        final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
        await http.post(
          url,
          headers: AppConfig.authJsonHeaders(idToken),
          body: AppConfig.encodeJsonBody({'minutes': minutes}),
        );
      }
    } catch (_) {
      // Ignorera klientfel – servern är källan till sanning, UI kan reagera på misslyckande
    }
  }

  static Future<void> setRating({required String id, required int score, String? comment}) async {
    await _col.doc(id).update({
      'ratingScore': score.clamp(1, 5),
      if (comment != null && comment.trim().isNotEmpty) 'ratingComment': comment.trim(),
    });
  }

  static Stream<List<CallSession>> streamAll({int limit = 200}) {
    return _colTyped
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  static Future<List<CallSession>> getAll({int limit = 1000}) async {
    final qs = await _colTyped.orderBy('startedAt', descending: true).limit(limit).get();
    return qs.docs.map((d) => d.data()).toList();
  }
}


