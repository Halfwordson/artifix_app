import 'package:flutter/material.dart';
import 'package:artifix_app/services/interest_service.dart';
import 'package:artifix_app/models/interest.dart';

class InterestListScreen extends StatefulWidget {
  const InterestListScreen({super.key});

  @override
  State<InterestListScreen> createState() => _InterestListScreenState();
}

class _InterestListScreenState extends State<InterestListScreen> {
  late Future<List<Interest>> _interestsFuture;

  @override
  void initState() {
    super.initState();
    _interestsFuture = InterestService.getAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Intresseanmälningar')),
      body: FutureBuilder<List<Interest>>(
        future: _interestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Fel: ${snapshot.error}'));
          }

          final interests = snapshot.data ?? [];

          if (interests.isEmpty) {
            return const Center(child: Text('Inga intresseanmälningar än.'));
          }

          return ListView.builder(
            itemCount: interests.length,
            itemBuilder: (context, index) {
              final interest = interests[index];
              return ListTile(
                title: Text(interest.name),
                subtitle: Text(interest.description),
                trailing: interest.isHandled
                    ? const Icon(Icons.check, color: Colors.green)
                    : const Icon(Icons.hourglass_bottom, color: Colors.orange),
              );
            },
          );
        },
      ),
    );
  }
}
