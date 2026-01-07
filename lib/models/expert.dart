import 'package:cloud_firestore/cloud_firestore.dart';

class Expert {
  final String id;
  final String displayName;
  final String phone;
  final List<String> skills;
  final int pricePerMinute;
  final bool isOnline;
  final double ratingAvg;
  final int numRatings;
  final String? photoUrl;
  final String? bio;
  final DateTime? createdAt;

  Expert({
    this.id = '',
    required this.displayName,
    required this.phone,
    this.skills = const [],
    this.pricePerMinute = 0,
    this.isOnline = false,
    this.ratingAvg = 0,
    this.numRatings = 0,
    this.photoUrl,
    this.bio,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'phone': phone,
      'skills': skills,
      'pricePerMinute': pricePerMinute,
      'isOnline': isOnline,
      'ratingAvg': ratingAvg,
      'numRatings': numRatings,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (bio != null) 'bio': bio,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  factory Expert.fromMap(Map<String, dynamic>? data, {required String id}) {
    data ??= const {};
    DateTime? parse(dynamic v) => v is Timestamp ? v.toDate() : v is DateTime ? v : null;
    return Expert(
      id: id,
      displayName: (data['displayName'] as String?)?.trim() ?? 'Okänd',
      phone: (data['phone'] as String?)?.trim() ?? '',
      skills: (data['skills'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      pricePerMinute: (data['pricePerMinute'] as num?)?.toInt() ?? 0,
      isOnline: (data['isOnline'] as bool?) ?? false,
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0,
      numRatings: (data['numRatings'] as num?)?.toInt() ?? 0,
      photoUrl: data['photoUrl'] as String?,
      bio: data['bio'] as String?,
      createdAt: parse(data['createdAt']),
    );
  }
}


