import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:artifix_app/models/interest.dart';
import 'package:artifix_app/services/interest_service.dart';
import 'package:artifix_app/components/empty_state.dart';

class AdminInterestScreen extends StatefulWidget {
  const AdminInterestScreen({super.key});

  @override
  State<AdminInterestScreen> createState() => _AdminInterestScreenState();
}

class _AdminInterestScreenState extends State<AdminInterestScreen> {
  late Future<List<Interest>> _interests;

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  void _loadInterests() {
    _interests = InterestService.getAll();
  }

  Future<void> _refresh() async {
    setState(_loadInterests);
  }

  Future<void> _handleMarkAsHandled(String id) async {
    await InterestService.markAsHandled(id);
    _refresh();
  }

  Future<void> _handleDelete(String id) async {
    await InterestService.delete(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Intresseanmälningar'),
        leading: IconButton(
          tooltip: 'Tillbaka',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/bookings');
            }
          },
        ),
      ),
      body: FutureBuilder<List<Interest>>(
        future: _interests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.error_outline,
              title: 'Kunde inte hämta ärenden',
              message: 'Prova igen senare.',
            );
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Inga intresseanmälningar',
              message: 'När gäster skickar in intresse visas de här.',
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                final interest = data[index];
                return ListTile(
                  title: Text(interest.name),
                  subtitle: Text(interest.description ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!interest.isHandled)
                        IconButton(
                          icon: const Icon(Icons.check),
                          tooltip: 'Markera som hanterad',
                          onPressed: () =>
                              _handleMarkAsHandled(interest.id),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Ta bort',
                        onPressed: () => _handleDelete(interest.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
