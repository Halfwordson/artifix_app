import 'package:flutter/material.dart';
import '../../models/expert.dart';
import '../../services/expert_service.dart';
import 'package:artifix_app/services/auth_service.dart';

class AdminExpertsScreen extends StatefulWidget {
  const AdminExpertsScreen({super.key});
  @override
  State<AdminExpertsScreen> createState() => _AdminExpertsScreenState();
}

class _AdminExpertsScreenState extends State<AdminExpertsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experter'),
        actions: [
          IconButton(
            tooltip: 'Uppdatera roll',
            icon: const Icon(Icons.verified_user),
            onPressed: () async {
              await AuthService.refreshIdToken();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔄 Roll uppdaterad (token uppfräschad)')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ny expert',
            onPressed: () => _openForm(context),
          ),
        ],
      ),
      body: StreamBuilder<List<Expert>>(
        stream: ExpertService.streamAll(onlyOnline: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const <Expert>[];
          if (items.isEmpty) {
            return const Center(child: Text('Inga experter än.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final e = items[i];
              return ListTile(
                title: Text(e.displayName),
                subtitle: Text('${e.skills.join(', ')} • ${e.pricePerMinute} kr/min'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            e.isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                              color: e.isOnline ? Colors.green : Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Tooltip(
                          message: 'Växla tillgänglighet',
                          child: Switch(
                            value: e.isOnline,
                            onChanged: (v) async {
                              try {
                                await ExpertService.update(e.id, {'isOnline': v});
                              } catch (err) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('❌ Kunde inte ändra online: $err')),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Redigera',
                      onPressed: () => _openForm(context, expert: e),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      tooltip: 'Ta bort',
                      onPressed: () async {
                        await ExpertService.remove(e.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(content: Text('🗑️ Expert raderad')));
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Expert? expert}) async {
    final nameCtrl = TextEditingController(text: expert?.displayName ?? '');
    final phoneCtrl = TextEditingController(text: expert?.phone ?? '');
    final skillsCtrl = TextEditingController(text: expert?.skills.join(', ') ?? '');
    final priceCtrl = TextEditingController(text: (expert?.pricePerMinute ?? 0).toString());
    bool isOnline = expert?.isOnline ?? false;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(expert == null ? 'Ny expert' : 'Redigera expert'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Namn')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Telefon')),
              TextField(controller: skillsCtrl, decoration: const InputDecoration(labelText: 'Kompetenser (komma-separerat)')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pris/minut (kr)')),
              Row(
                children: [
                  const Text('Online'),
                  Switch(value: isOnline, onChanged: (v) { isOnline = v; }),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Avbryt')),
          ElevatedButton(
            onPressed: () async {
              final skills = skillsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
              if (expert == null) {
                await ExpertService.create(Expert(
                  displayName: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  skills: skills,
                  pricePerMinute: price,
                  isOnline: isOnline,
                ));
              } else {
                await ExpertService.update(expert.id, {
                  'displayName': nameCtrl.text.trim(),
                  'phone': phoneCtrl.text.trim(),
                  'skills': skills,
                  'pricePerMinute': price,
                  'isOnline': isOnline,
                });
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Spara'),
          ),
        ],
      ),
    );
  }
}


