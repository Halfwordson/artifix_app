import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expert.dart';

class ExpertService {
  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col => _db.collection('experts');
  static CollectionReference<Expert> get _colTyped => _col.withConverter<Expert>(
        fromFirestore: (snap, _) => Expert.fromMap(snap.data(), id: snap.id),
        toFirestore: (expert, _) => expert.toMap(),
      );

  static Stream<List<Expert>> streamAll({bool onlyOnline = true}) {
    Query<Expert> q = _colTyped.orderBy('createdAt', descending: true);
    if (onlyOnline) q = q.where('isOnline', isEqualTo: true);
    return q.snapshots().map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  static Future<List<Expert>> getAll({bool onlyOnline = false}) async {
    Query<Expert> q = _colTyped.orderBy('createdAt', descending: true);
    if (onlyOnline) q = q.where('isOnline', isEqualTo: true);
    final qs = await q.get();
    return qs.docs.map((d) => d.data()).toList();
  }

  static Future<String> create(Expert expert) async {
    final ref = await _colTyped.add(expert);
    await ref.update({'createdAt': FieldValue.serverTimestamp()});
    return ref.id;
  }

  static Future<void> update(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  static Future<void> remove(String id) async {
    await _col.doc(id).delete();
  }
}


