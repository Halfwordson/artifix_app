// lib/screens/admin/backfill_created_at_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BackfillCreatedAtScreen extends StatefulWidget {
  const BackfillCreatedAtScreen({super.key});

  @override
  State<BackfillCreatedAtScreen> createState() =>
      _BackfillCreatedAtScreenState();
}

class _BackfillCreatedAtScreenState extends State<BackfillCreatedAtScreen> {
  static const String _adminEmail = 'admin@artifix.se';

  bool _isProcessing = false;
  String _log = '';
  late final String _email;

  @override
  void initState() {
    super.initState();
    _email = (FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase();
  }

  bool get _isAuthorized => _email == _adminEmail;

  Future<void> _runBackfill() async {
    if (!_isAuthorized) return; // dubbel-säkring

    setState(() {
      _isProcessing = true;
      _log = '⏳ Startar backfill...\n';
    });

    try {
      final col = FirebaseFirestore.instance.collection('interests');
      final snap = await col.get();

      int updated = 0;
      int skipped = 0;

      for (final doc in snap.docs) {
        final data = doc.data();
        final hasCreatedAt = data.containsKey('createdAt') && data['createdAt'] != null;

        if (!hasCreatedAt) {
          await doc.reference.update({'createdAt': FieldValue.serverTimestamp()});
          updated++;
          setState(() {
            _log += '✅ Uppdaterade: ${doc.id}\n';
          });
        } else {
          skipped++;
        }
      }

      setState(() {
        _log += '\n🎯 Klar!\n';
        _log += 'Uppdaterade: $updated\n';
        _log += 'Hoppade över (hade redan createdAt): $skipped\n';
      });
    } catch (e) {
      setState(() {
        _log += '\n❌ Fel: $e\n';
      });
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthorized) {
      // 🚫 Visas för alla som inte är admin@artifix.se
      return Scaffold(
        appBar: AppBar(title: const Text('Backfill CreatedAt')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, size: 56, color: Colors.redAccent),
                const SizedBox(height: 12),
                const Text(
                  'Access denied',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Den här sidan kan endast användas av $_adminEmail.\n'
                  'Du är inloggad som: ${_email.isEmpty ? 'okänd' : _email}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Tillbaka'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ✅ Admin-vy
    return Scaffold(
      appBar: AppBar(title: const Text('Backfill CreatedAt (admin)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilledButton.icon(
              onPressed: _isProcessing ? null : _runBackfill,
              icon: const Icon(Icons.play_arrow),
              label: Text(_isProcessing ? 'Kör…' : 'Kör backfill'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: Text(
                      _log.isEmpty
                          ? 'Tryck på "Kör backfill" för att sätta createdAt på alla dokument som saknar det.'
                          : _log,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
