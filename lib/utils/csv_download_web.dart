import 'dart:html' as html;

void downloadCsv(String csvData, {required String filename}) {
  try {
    final blob = html.Blob([csvData], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)..setAttribute('download', filename);
    anchor.click();
    html.Url.revokeObjectUrl(url);
  } catch (_) {
    // Ignore on web errors
  }
}


