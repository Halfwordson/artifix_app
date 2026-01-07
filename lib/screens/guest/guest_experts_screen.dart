import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/expert_service.dart';
import '../../services/call_session_service.dart';
import '../../models/expert.dart';
import 'package:artifix_app/services/credits_service.dart';
import 'package:http/http.dart' as http;
import 'package:artifix_app/utils/web_location.dart';
import 'package:artifix_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:artifix_app/config/app_config.dart';

class GuestExpertsScreen extends StatefulWidget {
  const GuestExpertsScreen({super.key});
  @override
  State<GuestExpertsScreen> createState() => _GuestExpertsScreenState();
}

class _GuestExpertsScreenState extends State<GuestExpertsScreen> {
  String _query = '';

  Future<void> _showRatingDialog({required String sessionId, required DateTime startedAt}) async {
    double score = 5;
    final commentCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Text('Betygsätt samtalet'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('1'),
                  Expanded(
                    child: Slider(
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: score.round().toString(),
                      value: score,
                      onChanged: (v) => setLocalState(() => score = v),
                    ),
                  ),
                  const Text('5'),
                ],
              ),
              TextField(
                controller: commentCtrl,
                decoration: const InputDecoration(labelText: 'Kommentar (valfritt)'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Stäng')),
            ElevatedButton(
              onPressed: () async {
                await CallSessionService.endSessionWithDuration(id: sessionId, startedAt: startedAt);
                await CallSessionService.setRating(id: sessionId, score: score.round(), comment: commentCtrl.text);
                if (context.mounted) Navigator.pop(context);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Tack för din feedback!')));
              },
              child: const Text('Skicka'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experter'),
        actions: [
          IconButton(
            tooltip: 'Synka kredit',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await AuthService.refreshIdToken();
              final m = await CreditsService.getMyMinutes();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Kredit synkad: ${m}m')),
              );
              setState(() {});
            },
          ),
          TextButton.icon(
            onPressed: () async {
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
                  // ignore: use_build_context_synchronously
                  await launchUrl(Uri.parse(url));
                }
              } else {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Checkout-fel: ${resp.statusCode} ${resp.body}')),
                );
              }
            },
            icon: const Icon(Icons.shopping_cart_checkout),
            label: const Text('Köp 10 min'),
          ),
          StreamBuilder<int>(
            stream: CreditsService.streamMyMinutes(),
            builder: (context, snap) {
              final m = snap.data ?? 0;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  label: Text('${m}m'),
                  visualDensity: VisualDensity.compact,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Sök namn eller kompetens...'),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Expert>>(
              stream: ExpertService.streamAll(onlyOnline: true),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var items = snapshot.data!;
                if (_query.isNotEmpty) {
                  items = items.where((e) =>
                    e.displayName.toLowerCase().contains(_query) ||
                    e.skills.any((s) => s.toLowerCase().contains(_query))
                  ).toList();
                }
                if (items.isEmpty) {
                  return const Center(child: Text('Inga experter online just nu.'));
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final e = items[i];
                    return ListTile(
                      title: Text(e.displayName),
                      subtitle: Text('${e.skills.join(', ')} • ${e.pricePerMinute} kr/min'),
                      trailing: SizedBox(
                        width: 130,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.call),
                          label: const Text('Ring'),
                          style: ElevatedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () async {
                          await AuthService.ensureAnonymousSignIn();
                          final uid = FirebaseAuth.instance.currentUser?.uid;
                          final startedAt = DateTime.now();
                          // Gate: kräver kredit
                          final credits = await CreditsService.getMyMinutes();
                          if (credits <= 0) {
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
                              final url = RegExp('"url"s*:s*"([^"]+)"').firstMatch(resp.body)?.group(1);
                              if (url != null) {
                                // ignore: use_build_context_synchronously
                                await launchUrl(Uri.parse(url));
                              }
                            } else {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Checkout-fel: ${resp.statusCode}')),
                              );
                            }
                            return;
                          }
                          final sessionId = await CallSessionService.createStart(
                            expertId: e.id,
                            expertName: e.displayName,
                            callerUid: uid,
                          );
                          final uri = Uri.parse('tel:${e.phone}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Kunde inte öppna telefonappen')),
                            );
                          }
                          if (!mounted) return;
                          await _showRatingDialog(sessionId: sessionId, startedAt: startedAt);
                        },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


