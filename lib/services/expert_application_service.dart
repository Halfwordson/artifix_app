import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:artifix_app/models/expert_application.dart';

class ExpertApplicationService {
  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col => _db.collection('expertApplications');

  static Future<String> submit(ExpertApplication app) async {
    final data = app.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _col.add(data);
    return ref.id;
  }
}


