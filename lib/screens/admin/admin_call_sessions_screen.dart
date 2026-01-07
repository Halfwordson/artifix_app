import 'package:flutter/material.dart';
import 'package:artifix_app/models/call_session.dart';
import 'package:artifix_app/services/call_session_service.dart';
import 'package:artifix_app/utils/csv_export.dart';
import 'package:artifix_app/utils/date_formatting.dart';

class AdminCallSessionsScreen extends StatefulWidget {
  const AdminCallSessionsScreen({super.key});

  @override
  State<AdminCallSessionsScreen> createState() => _AdminCallSessionsScreenState();
}

class _AdminCallSessionsScreenState extends State<AdminCallSessionsScreen> {
  bool _exporting = false;

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final sessions = await CallSessionService.getAll(limit: 2000);
      CSVExport.exportCallSessions(sessions);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📄 Export genomförd')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Exportfel: $e')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Samtalsloggar'),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Exportera CSV',
              onPressed: _export,
            ),
        ],
      ),
      body: StreamBuilder<List<CallSession>>(
        stream: CallSessionService.streamAll(limit: 500),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('❌ Fel: ${snapshot.error}'));
          }
          final items = snapshot.data ?? const <CallSession>[];
          if (items.isEmpty) {
            return const Center(child: Text('Inga samtal ännu.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final s = items[i];
              final start = s.startedAt != null ? DateFormatting.formatDateTime(s.startedAt!) : 'okänt';
              final end = s.endedAt != null ? DateFormatting.formatDateTime(s.endedAt!) : '—';
              final dur = s.durationSec != null ? '${s.durationSec} s' : '—';
              final rating = s.ratingScore != null ? '${s.ratingScore}/5' : '—';
              return ListTile(
                title: Text(s.expertName ?? s.expertId),
                subtitle: Text('Start: $start • Slut: $end • Varaktighet: $dur'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Status: ${s.status}') ,
                    Text('Rating: $rating'),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}


