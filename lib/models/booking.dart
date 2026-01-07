// lib/models/booking.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_status.dart';

class Booking {
  final String id;
  final String? title;
  final String? description;
  final BookingStatus? status; // Normaliserad status via enum
  final DateTime? date; // befintligt fält du redan använder i UI
  final DateTime? createdAt; // NYTT
  final String? assignedTo; // uid för hantverkare som claimat
  final String? assignedToEmail; // denormaliserad e-post för visning

  Booking({
    this.id = '',
    this.title,
    this.description,
    this.status,
    this.date,
    this.createdAt,
    this.assignedTo,
    this.assignedToEmail,
  });

  Booking copyWith({
    String? id,
    String? title,
    String? description,
    BookingStatus? status,
    DateTime? date,
    DateTime? createdAt,
    String? assignedTo,
    String? assignedToEmail,
  }) {
    return Booking(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToEmail: assignedToEmail ?? this.assignedToEmail,
    );
  }

  Map<String, dynamic> toMap({bool includeCreatedAt = false}) {
    return {
      'title': title,
      'description': description,
      'status': status?.value,
      'date': date,
      'assignedTo': assignedTo,
      'assignedToEmail': assignedToEmail,
      // Vi skriver INTE createdAt här normalt; services sätter serverTimestamp().
      if (includeCreatedAt && createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  factory Booking.fromMap(Map<String, dynamic>? data, {required String id}) {
    if (data == null) {
      return Booking(id: id);
    }

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      if (v is String) {
        // ISO8601 fallback
        try {
          return DateTime.parse(v);
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    return Booking(
      id: id,
      title: data['title'] as String?,
      description: data['description'] as String?,
      status: BookingStatus.fromString(data['status'] as String?),
      date: parseDate(data['date']),
      createdAt: parseDate(data['createdAt']),
      assignedTo: data['assignedTo'] as String?,
      assignedToEmail: data['assignedToEmail'] as String?,
    );
  }
}
