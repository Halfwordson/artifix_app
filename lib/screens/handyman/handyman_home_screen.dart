import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:artifix_app/models/interest.dart';
import 'package:artifix_app/services/interest_service.dart';
import 'package:artifix_app/services/auth_service.dart';
import 'package:artifix_app/utils/csv_export_interest.dart';
import 'package:artifix_app/components/empty_state.dart';
import 'package:artifix_app/services/booking_service.dart';
import 'package:artifix_app/components/booking_card.dart';
import 'package:artifix_app/models/booking.dart';
import 'package:artifix_app/models/booking_status.dart';

class HandymanHomeScreen extends StatefulWidget {
  const HandymanHomeScreen({super.key});

  @override
  State<HandymanHomeScreen> createState() => _HandymanHomeScreenState();
}

class _HandymanHomeScreenState extends State<HandymanHomeScreen> {
  late Future<List<Interest>> _interests;
  Stream<List<Booking>>? _myJobs;
  Stream<List<Booking>>? _available;
  final ScrollController _listCtrl = ScrollController();
  bool _showToTop = false;

  @override
  void initState() {
    super.initState();
    _loadInterests();
    _listCtrl.addListener(() {
      final shouldShow = _listCtrl.offset > 600;
      if (shouldShow != _showToTop && mounted) {
        setState(() => _showToTop = shouldShow);
      }
    });
  }

  void _loadInterests() {
    _interests = InterestService.getAll();
    final uid = AuthService.currentUser?.uid;
    if (uid != null) {
      _myJobs = BookingService.getHandymanBookingsStream(userId: uid);
    }
    _available = BookingService.getAvailableBookingsStream(limit: 50);
  }

  Future<void> _refresh() async {
    setState(() {
      _loadInterests();
    });
  }

  Future<void> _handleMarkAsHandled(String id) async {
    try {
      await InterestService.markAsHandled(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Ärendet markerat som hanterat')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Fel vid uppdatering: $e')),
      );
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (context.mounted) context.go('/login');
  }

  Future<void> _handleExport() async {
    try {
      final interests = await _interests;
      CSVExportInterest.export(interests);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📄 Export genomförd')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Fel vid export: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inkomna ärenden & Mina uppdrag'),
        actions: [
          IconButton(
            icon: const Icon(Icons.verified_user),
            tooltip: 'Uppdatera roll',
            onPressed: () async {
              await AuthService.refreshIdToken();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔄 Roll uppdaterad (token uppfräschad)')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logga ut',
            onPressed: _logout,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Exportera till CSV',
            onPressed: _handleExport,
          ),
        ],
      ),
      body: FutureBuilder<List<Interest>>(
        future: _interests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('❌ Fel vid hämtning: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('📭 Inga ärenden än.'));
          }

          final interests = snapshot.data!;
          interests.sort((a, b) {
            if (a.isHandled == b.isHandled) return 0;
            return a.isHandled ? 1 : -1;
          });

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              controller: _listCtrl,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text('Mina uppdrag', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (_myJobs != null)
                  StreamBuilder<List<Booking>>(
                    stream: _myJobs,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      final jobs = snap.data ?? const <Booking>[];
                       if (jobs.isEmpty) {
                         return const EmptyState(
                           icon: Icons.work_outline,
                           title: 'Inga tilldelade uppdrag',
                           message: 'När du claimar ett uppdrag visas det här.',
                         );
                       }
                       return Column(
                        children: jobs.map((b) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: BookingCard(
                            booking: b,
                            onHandle: b.status == BookingStatus.inProgress ? () => BookingService.markAsHandled(b.id) : null,
                          ),
                        )).toList(),
                      );
                    },
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Text('Tillgängliga uppdrag', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                if (_available != null)
                  StreamBuilder<List<Booking>>(
                    stream: _available,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      final jobs = snap.data ?? const <Booking>[];
                       if (jobs.isEmpty) {
                         return const EmptyState(
                           icon: Icons.hourglass_empty,
                           title: 'Inga tillgängliga uppdrag',
                           message: 'Prova igen om en stund eller uppdatera.',
                         );
                       }
                       return Column(
                        children: jobs.map((b) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: BookingCard(
                            booking: b,
                            onClaim: () async {
                              final uid = AuthService.currentUser?.uid;
                              final email = AuthService.currentUser?.email;
                              if (uid == null) return;
                              await BookingService.claimBooking(id: b.id, userId: uid, userEmail: email);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Uppdrag claimat')));
                            },
                          ),
                        )).toList(),
                      );
                    },
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Text('Inkomna ärenden', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                ...List.generate(interests.length, (index) {
                  final item = interests[index];
                  final isHandled = item.isHandled;
                  return Opacity(
                    opacity: isHandled ? 0.5 : 1.0,
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('📧 ${item.email}'),
                            Text('📞 ${item.phone}'),
                            const SizedBox(height: 6),
                            Text(item.description),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isHandled ? Icons.check_circle : Icons.hourglass_empty,
                                      color: isHandled ? Colors.green : Colors.orange,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isHandled ? 'Hanterad' : 'Ej hanterad',
                                      style: TextStyle(
                                        color: isHandled ? Colors.green : Colors.orange,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (!isHandled)
                                  ElevatedButton(
                                    onPressed: () => _handleMarkAsHandled(item.id),
                                    child: const Text('Markera som hanterad'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _showToTop
          ? FloatingActionButton.small(
              onPressed: () {
                _listCtrl.animateTo(0,
                    duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
              },
              tooltip: 'Till toppen',
              child: const Icon(Icons.keyboard_arrow_up),
            )
          : null,
    );
  }
}
