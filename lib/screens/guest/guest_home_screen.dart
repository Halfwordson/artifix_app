// lib/screens/guest/guest_home_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:artifix_app/services/credits_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:artifix_app/utils/web_location.dart';
import '../../services/auth_service.dart';
import 'package:artifix_app/config/app_config.dart';

import '../../models/booking.dart';
import '../../models/booking_status.dart';
import '../../utils/date_formatting.dart';
import '../../services/booking_service.dart';

class GuestHomeScreen extends StatefulWidget {
  const GuestHomeScreen({super.key});

  @override
  State<GuestHomeScreen> createState() => _GuestHomeScreenState();
}

class _GuestHomeScreenState extends State<GuestHomeScreen> {
  bool _loading = false;
  String? _error;
  List<Booking> _bookings = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.ensureAnonymousSignIn();
      final items = await BookingService.getGuestBookings(status: 'available');
      if (!mounted) return;
      setState(() {
        _bookings = items;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fel vid hämtning: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refresh() async {
    await _load();
  }

  Future<void> _syncCredits() async {
    try {
      await AuthService.refreshIdToken();
      final minutes = await CreditsService.getMyMinutes();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kredit synkad: ${minutes}m')),
      );
      setState(() {}); // trigga rebuild av chip om nödvändigt
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kunde inte synka kredit: $e')),
      );
    }
  }

  void _goToInterest() {
    context.push('/interest');
  }

  void _goToExperts() {
    context.push('/experts');
  }

  void _goToExpertApply() {
    context.push('/expert-apply');
  }

  Future<void> _goToLogin() async {
    try {
      // Viktigt: logga ut först, annars blockerar redirecten /login
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Ignorera – vi försöker ändå gå vidare
    }
    if (!mounted) return;
    context.go('/login');
  }

  // UI handlers för AppBar-förslag
  void _onRefresh() => _syncCredits();
  void _onBuy10Minutes() => _buy10Minutes();
  void _onBecomeExpert() => _goToExpertApply();
  void _onOpenSettings() {}

  Future<void> _buy10Minutes() async {
    await AuthService.ensureAnonymousSignIn();
    if (!AppConfig.isPaymentConfigured) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Betalning ej konfigurerad')),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';
    final idToken = await user?.getIdToken();
    final href = currentLocationHref();
    final successUrl = AppConfig.successUrl(href);
    final cancelUrl = AppConfig.cancelUrl(href);
    final resp = await http.post(
      Uri.parse(AppConfig.checkoutFunctionUrl),
      headers: AppConfig.authJsonHeaders(idToken),
      body: AppConfig.encodeJsonBody({
        'priceId': AppConfig.stripePrice10m,
        'quantity': 1,
        'successUrl': successUrl,
        'cancelUrl': cancelUrl,
        'uid': uid,
      }),
    );
    if (resp.statusCode == 200) {
      final url = RegExp('"url"\\s*:\\s*"([^"]+)"').firstMatch(resp.body)?.group(1);
      if (url != null) {
        await launchUrl(Uri.parse(url));
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout-fel: ${resp.statusCode} ${resp.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artifix'),
        toolbarHeight: 72,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Uppdatera',
            onPressed: _onRefresh,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'become_expert':
                  _onBecomeExpert();
                  break;
                case 'settings':
                  _onOpenSettings();
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'become_expert',
                child: Text('Bli expert'),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: Text('Inställningar'),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  StreamBuilder<int>(
                    stream: CreditsService.streamMyMinutes(),
                    builder: (context, snap) {
                      final minutes = snap.data ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(
                          label: Text('${minutes}m'),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    },
                  ),
                  TextButton.icon(
                    onPressed: _onBuy10Minutes,
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Köp 10 min'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _onBecomeExpert,
                    child: const Text('Bli expert'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToInterest,
        icon: const Icon(Icons.edit),
        label: const Text('Lämna intresse'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _goToExperts,
                icon: const Icon(Icons.support_agent),
                label: const Text('Hitta expert'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _goToInterest,
                icon: const Icon(Icons.edit_note),
                label: const Text('Lämna intresse'),
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _bookings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _bookings.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 48),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Fel vid hämtning: $_error',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    if (_bookings.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 48),
          Center(child: Text('Inga bokningar tillgängliga just nu.')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _bookings.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final b = _bookings[index];

        final created =
            b.createdAt != null ? DateFormatting.formatDateTime(b.createdAt!) : 'okänt';
        final dateStr = b.date != null ? DateFormatting.formatDateTime(b.date!) : null;

        return ListTile(
          title: Text(b.title ?? 'Bokning'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (b.description != null && b.description!.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    b.description!.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(height: 4),
              Text('Skapad: $created${dateStr != null ? ' • Datum: $dateStr' : ''}'),
            ],
          ),
          trailing: _StatusChip(status: b.status),
          onTap: _goToInterest, // gäst ska lämna intresse, inte öppna detaljer
        );
      },
    );
  }

  // Centraliserad i DateFormatting
}

class _StatusChip extends StatelessWidget {
  final BookingStatus? status;
  const _StatusChip({this.status});

  @override
  Widget build(BuildContext context) {
    final s = status ?? BookingStatus.available;
    final label = s.displayLabel;
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
