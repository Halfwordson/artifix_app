// lib/services/interest_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/interest.dart';

class InterestService {
  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('interests');

  // Skapa – createdAt sätts av servern
  static Future<String> submitInterest(Interest interest) async {
    final doc = await _col.add({
      ...interest.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  // Läsa alla (exempel – justera efter behov)
  static Future<List<Interest>> getAll({bool onlyUnhandled = false}) async {
    Query<Map<String, dynamic>> q = _col.orderBy('createdAt', descending: true);
    if (onlyUnhandled) q = q.where('isHandled', isEqualTo: false);
    final snap = await q.get();
    return snap.docs
        .map((d) => Interest.fromMap(d.data(), id: d.id))
        .toList();
  }

  // Realtime stream (adminvy)
  static Stream<List<Interest>> getAllStream({bool onlyUnhandled = false}) {
    Query<Map<String, dynamic>> q = _col.orderBy('createdAt', descending: true);
    if (onlyUnhandled) q = q.where('isHandled', isEqualTo: false);
    return q.snapshots().map(
          (qs) => qs.docs
              .map((d) => Interest.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  static Future<void> markAsHandled(String id, {bool handled = true}) {
    return _col.doc(id).update({'isHandled': handled});
  }

  static Future<void> delete(String id) => _col.doc(id).delete();
}
