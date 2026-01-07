// lib/services/booking_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';
import '../models/booking_status.dart';

class BookingService {
  static final _db = FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _col => _db.collection('bookings');
  static CollectionReference<Booking> get _colTyped => _db
      .collection('bookings')
      .withConverter<Booking>(
        fromFirestore: (snap, _) => Booking.fromMap(snap.data(), id: snap.id),
        toFirestore: (booking, _) => booking.toMap(),
      );

  // Admin: hämta alla (ej realtid)
  static Future<List<Booking>> getAllBookings() async {
    final qs = await _colTyped.orderBy('createdAt', descending: true).get();
    return qs.docs.map((d) => d.data()).toList();
  }

  // Admin: realtime
  static Stream<List<Booking>> getBookingsStream({int limit = 50}) {
    return _colTyped
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  static Future<List<Booking>> getBookingsPage({
    required int limit,
    DateTime? startAfter,
    BookingStatus? statusEqual,
  }) async {
    Query<Booking> q = _colTyped.orderBy('createdAt', descending: true).limit(limit);
    if (statusEqual != null) {
      q = q.where('status', isEqualTo: statusEqual.value);
    }
    if (startAfter != null) {
      q = q.startAfter([Timestamp.fromDate(startAfter)]);
    }
    final qs = await q.get();
    return qs.docs.map((d) => d.data()).toList();
  }

  // Gäst: FUTURE (behåller din gamla signatur)
  static Future<List<Booking>> getGuestBookings({String status = 'new'}) async {
    final qs = await _colTyped
        .where('status', isEqualTo: BookingStatus.fromString(status).value)
        .orderBy('createdAt', descending: true)
        .get();
    return qs.docs.map((d) => d.data()).toList();
  }

  // Gäst: STREAM (ny, om du vill uppgradera UI senare)
  static Stream<List<Booking>> getGuestBookingsStream({String status = 'new'}) {
    return _colTyped
        .where('status', isEqualTo: BookingStatus.fromString(status).value)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  static Stream<List<Booking>> getHandymanBookingsStream({required String userId, bool onlyActive = true}) {
    Query<Booking> q = _colTyped
        .where('assignedTo', isEqualTo: userId)
        .orderBy('createdAt', descending: true);
    if (onlyActive) {
      q = q.where('status', isEqualTo: BookingStatus.inProgress.value);
    }
    return q.snapshots().map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  static Stream<List<Booking>> getAvailableBookingsStream({int limit = 50}) {
    return _colTyped
        .where('status', isEqualTo: BookingStatus.available.value)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  // Skapa — createdAt sätts med serverTimestamp()
  static Future<String> createBooking(Booking booking) async {
    final ref = await _col.add({
      ...booking.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  static Future<String> addBooking(Booking booking) => createBooking(booking);

  static Future<void> updateBooking(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }

  static Future<void> deleteBooking(String id) async {
    await _col.doc(id).delete();
  }

  static Future<void> markAsHandled(String id) async {
    await _col.doc(id).update({'status': BookingStatus.handled.value});
  }

  static Future<void> claimBooking({
    required String id,
    required String userId,
    String? userEmail,
  }) async {
    await _col.doc(id).update({
      'status': BookingStatus.inProgress.value,
      'assignedTo': userId,
      if (userEmail != null) 'assignedToEmail': userEmail,
    });
  }

  // Backfill-chunk
  static Future<int> backfillMissingCreatedAt({int limit = 500}) async {
    final qs = await _col.limit(limit).get();
    final toFix = <QueryDocumentSnapshot<Map<String, dynamic>>>[];

    for (final d in qs.docs) {
      final data = d.data();
      if (!data.containsKey('createdAt') || data['createdAt'] == null) {
        toFix.add(d);
      }
    }
    if (toFix.isEmpty) return 0;

    final batch = _db.batch();
    final now = FieldValue.serverTimestamp();
    for (final d in toFix) {
      batch.update(d.reference, {'createdAt': now});
    }
    await batch.commit();
    return toFix.length;
  }

  // Backfill full
  static Future<int> backfillAllMissingCreatedAt({int pageSize = 500}) async {
    int total = 0;
    while (true) {
      final fixed = await backfillMissingCreatedAt(limit: pageSize);
      total += fixed;
      if (fixed == 0) break;
    }
    return total;
  }
}
