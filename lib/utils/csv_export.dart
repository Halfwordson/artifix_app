import 'package:artifix_app/utils/csv_download.dart';
import 'package:artifix_app/models/booking.dart';
import 'package:artifix_app/models/booking_status.dart';
import 'package:artifix_app/models/call_session.dart';
import 'package:artifix_app/utils/date_formatting.dart';

class CSVExport {
  static void exportBookings(List<Booking> bookings) {
    final headers = ['ID', 'Titel', 'Beskrivning', 'Datum', 'Status'];

    final rows = bookings.map((b) {
      return [
        b.id,
        b.title ?? '',
        b.description ?? '',
        b.date != null ? DateFormatting.formatDate(b.date!) : '',
        (b.status ?? BookingStatus.available).value,
      ];
    }).toList();

    final csvData = [
      headers,
      ...rows,
    ].map((e) => e.map(_escape).join(',')).join('\n');

    downloadCsv(csvData, filename: 'bokningar.csv');
  }

  static void exportCallSessions(List<CallSession> sessions) {
    final headers = [
      'ID',
      'Expert ID',
      'Expert namn',
      'Caller UID',
      'Start',
      'Slut',
      'Duration (sek)',
      'Status',
      'Rating',
      'Kommentar',
    ];

    final rows = sessions.map((s) {
      return [
        s.id,
        s.expertId,
        s.expertName ?? '',
        s.callerUid ?? '',
        s.startedAt != null ? DateFormatting.formatDateTime(s.startedAt!) : '',
        s.endedAt != null ? DateFormatting.formatDateTime(s.endedAt!) : '',
        s.durationSec?.toString() ?? '',
        s.status,
        s.ratingScore?.toString() ?? '',
        s.ratingComment ?? '',
      ];
    }).toList();

    final csvData = [
      headers,
      ...rows,
    ].map((e) => e.map(_escape).join(',')).join('\n');

    downloadCsv(csvData, filename: 'call_sessions.csv');
  }

  static String _escape(dynamic value) {
    final safeValue = value?.toString() ?? '';
    return '"${safeValue.replaceAll('"', '""')}"';
  }
}
