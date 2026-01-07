import 'package:flutter_test/flutter_test.dart';
import 'package:artifix_app/models/call_session.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  test('CallSession toMap/fromMap roundtrip', () {
    final now = DateTime.now();
    final session = CallSession(
      id: 'x',
      expertId: 'e1',
      expertName: 'Expert',
      callerUid: 'u1',
      startedAt: now,
      endedAt: now.add(const Duration(minutes: 1)),
      durationSec: 60,
      status: 'ended',
      ratingScore: 5,
      ratingComment: 'Bra',
    );
    final map = session.toMap();
    // Emulera firestore serialization roundtrip
    final back = CallSession.fromMap({
      'expertId': map['expertId'],
      'expertName': map['expertName'],
      'callerUid': map['callerUid'],
      'startedAt': Timestamp.fromDate(now),
      'endedAt': Timestamp.fromDate(now.add(const Duration(minutes: 1))),
      'durationSec': 60,
      'status': 'ended',
      'ratingScore': 5,
      'ratingComment': 'Bra',
    }, id: 'x');
    expect(back.expertId, 'e1');
    expect(back.expertName, 'Expert');
    expect(back.callerUid, 'u1');
    expect(back.durationSec, 60);
    expect(back.status, 'ended');
    expect(back.ratingScore, 5);
    expect(back.ratingComment, 'Bra');
  });
}


