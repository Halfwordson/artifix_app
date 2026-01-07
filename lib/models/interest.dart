// lib/models/interest.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Interest {
  final String id;
  final String name;
  final String? email;       // nullable
  final String? phone;       // nullable
  final String description;
  final bool isHandled;
  final DateTime? createdAt; // nullable

  Interest({
    required this.id,
    required this.name,
    required this.description,
    required this.isHandled,
    this.email,
    this.phone,
    this.createdAt,
  });

  Interest copyWith({
    String? id,
    String? name,
    String? description,
    bool? isHandled,
    String? email,
    String? phone,
    DateTime? createdAt,
  }) {
    return Interest(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isHandled: isHandled ?? this.isHandled,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = false}) {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'isHandled': isHandled,
      // Skriv endast fält om de inte är null – snyggare i Firestore
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    };
    if (includeCreatedAt && createdAt != null) {
      map['createdAt'] = Timestamp.fromDate(createdAt!);
    }
    return map;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) {
      try { return DateTime.parse(v); } catch (_) { return null; }
    }
    return null;
  }

  factory Interest.fromMap(Map<String, dynamic>? data, {required String id}) {
    if (data == null) {
      return Interest(
        id: id,
        name: '',
        description: '',
        isHandled: false,
      );
    }
    return Interest(
      id: id,
      name: (data['name'] ?? '') as String,
      email: data['email'] as String?,           // kan vara null
      phone: data['phone'] as String?,           // kan vara null
      description: (data['description'] ?? '') as String,
      isHandled: (data['isHandled'] ?? false) as bool,
      createdAt: _parseDate(data['createdAt']),
    );
  }
}
