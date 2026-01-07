import 'package:cloud_firestore/cloud_firestore.dart';

class CallSession {
  final String id;
  final String expertId;
  final String? expertName;
  final String? callerUid;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? durationSec;
  final String status; // started, ended, canceled
  final int? ratingScore; // 1-5
  final String? ratingComment;

  CallSession({
    this.id = '',
    required this.expertId,
    this.expertName,
    this.callerUid,
    this.startedAt,
    this.endedAt,
    this.durationSec,
    this.status = 'started',
    this.ratingScore,
    this.ratingComment,
  });

  Map<String, dynamic> toMap() {
    return {
      'expertId': expertId,
      if (expertName != null) 'expertName': expertName,
      if (callerUid != null) 'callerUid': callerUid,
      if (startedAt != null) 'startedAt': Timestamp.fromDate(startedAt!),
      if (endedAt != null) 'endedAt': Timestamp.fromDate(endedAt!),
      if (durationSec != null) 'durationSec': durationSec,
      'status': status,
      if (ratingScore != null) 'ratingScore': ratingScore,
      if (ratingComment != null) 'ratingComment': ratingComment,
    };
  }

  factory CallSession.fromMap(Map<String, dynamic>? data, {required String id}) {
    data ??= const {};
    DateTime? parse(dynamic v) => v is Timestamp ? v.toDate() : v is DateTime ? v : null;
    return CallSession(
      id: id,
      expertId: (data['expertId'] as String?) ?? '',
      expertName: data['expertName'] as String?,
      callerUid: data['callerUid'] as String?,
      startedAt: parse(data['startedAt']),
      endedAt: parse(data['endedAt']),
      durationSec: (data['durationSec'] as num?)?.toInt(),
      status: (data['status'] as String?) ?? 'started',
      ratingScore: (data['ratingScore'] as num?)?.toInt(),
      ratingComment: data['ratingComment'] as String?,
    );
  }
}


