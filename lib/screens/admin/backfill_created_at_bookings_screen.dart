// lib/screens/admin/backfill_created_at_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/booking_service.dart';

class BackfillCreatedAtBookingsScreen extends StatefulWidget {
  const BackfillCreatedAtBookingsScreen({super.key});

  @override
  State<BackfillCreatedAtBookingsScreen> createState() => _BackfillCreatedAtBookingsScreenState();
}

class _BackfillCreatedAtBookingsScreenState extends State<BackfillCreatedAtBookingsScreen> {
  bool _running = false;
  int _fixed = 0;
  String? _error;

  Future<void> _runBackfill() async {
    setState(() { _running = true; _error = null; });
    try {
      final count = await BookingService.backfillAllMissingCreatedAt(pageSize: 500);
      if (!mounted) return;
      setState(() { _fixed = count; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Klar: satte createdAt på $count bokningar')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fel: $e')),
      );
    } finally {
      if (mounted) setState(() { _running = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backfill – Bookings.createdAt'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detta verktyg sätter createdAt på bokningar som saknar det. '
              'Tryggt att köra flera gånger; den hoppar över de som redan har värdet.',
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text('Fel: $_error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _running ? null : _runBackfill,
                  child: _running ? const CircularProgressIndicator() : const Text('Kör backfill'),
                ),
                const SizedBox(width: 12),
                Text('Satta poster: $_fixed'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
