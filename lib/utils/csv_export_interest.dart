import 'package:artifix_app/utils/csv_download.dart';
import 'package:artifix_app/models/interest.dart';

class CSVExportInterest {
  static void export(List<Interest> interests) {
    final headers = ['ID', 'Namn', 'E-post', 'Telefon', 'Beskrivning', 'Hanterad'];

    final rows = interests.map((i) {
      return [
        i.id,
        i.name,
        i.email,
        i.phone,
        i.description,
        i.isHandled ? 'Ja' : 'Nej',
      ];
    }).toList();

    final csvData = [
      headers,
      ...rows,
    ].map((e) => e.map(_escape).join(',')).join('\n');

    downloadCsv(csvData, filename: 'intresseanmalningar.csv');
  }

  static String _escape(dynamic value) {
    final safeValue = value?.toString() ?? '';
    return '"${safeValue.replaceAll('"', '""')}"';
  }
}
