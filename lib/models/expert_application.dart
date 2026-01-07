import 'package:cloud_firestore/cloud_firestore.dart';

class ExpertApplication {
  final String id;
  final String name;
  final String phone;
  final List<String> skills;
  final int pricePerMinute;
  final String? message;
  final DateTime? createdAt;

  ExpertApplication({
    this.id = '',
    required this.name,
    required this.phone,
    required this.skills,
    required this.pricePerMinute,
    this.message,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'skills': skills,
      'pricePerMinute': pricePerMinute,
      if (message != null && message!.trim().isNotEmpty) 'message': message!.trim(),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }
}


