import 'package:flutter/material.dart';

enum BookingStatus {
  available('available'),
  handled('handled'),
  cancelled('cancelled'),
  inProgress('in_progress');

  const BookingStatus(this.value);
  final String value;

  /// Konverterar från string till enum
  static BookingStatus fromString(String? value) {
    if (value == null) return BookingStatus.available;
    
    final normalized = value.trim().toLowerCase();
    switch (normalized) {
      case 'handled':
      case 'done':
        return BookingStatus.handled;
      case 'tillgänglig':
      case 'tillganglig':
      case 'available':
        return BookingStatus.available;
      case 'cancelled':
      case 'canceled':
        return BookingStatus.cancelled;
      case 'in_progress':
      case 'inprogress':
        return BookingStatus.inProgress;
      default:
        return BookingStatus.available;
    }
  }

  /// Svenska etiketter för UI
  String get displayLabel {
    switch (this) {
      case BookingStatus.available:
        return 'Tillgänglig';
      case BookingStatus.handled:
        return 'Hanterad';
      case BookingStatus.cancelled:
        return 'Avbokad';
      case BookingStatus.inProgress:
        return 'Pågående';
    }
  }

  /// Färger för UI
  Color get color {
    switch (this) {
      case BookingStatus.available:
        return const Color(0xFFF59E0B); // Pending
      case BookingStatus.handled:
        return const Color(0xFF10B981); // Completed
      case BookingStatus.cancelled:
        return const Color(0xFFDC2626); // Canceled
      case BookingStatus.inProgress:
        return const Color(0xFF3B82F6); // In progress
    }
  }

  /// Ikoner för UI
  IconData get icon {
    switch (this) {
      case BookingStatus.available:
        return Icons.schedule;
      case BookingStatus.handled:
        return Icons.check_circle;
      case BookingStatus.cancelled:
        return Icons.cancel;
      case BookingStatus.inProgress:
        return Icons.pending;
    }
  }

  /// Är statusen aktiv (kan hanteras)
  bool get isActive => this == BookingStatus.available || this == BookingStatus.inProgress;

  /// Är statusen slutförd
  bool get isCompleted => this == BookingStatus.handled;

  /// Är statusen avbruten
  bool get isCancelled => this == BookingStatus.cancelled;
}
