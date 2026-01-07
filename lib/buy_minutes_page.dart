import 'package:flutter/material.dart';
import 'payments.dart'; // här ligger buyTenMinutes()
import 'components/credits_app_bar.dart';

class BuyMinutesPage extends StatelessWidget {
  const BuyMinutesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CreditsAppBar(),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              await buyTenMinutes(); // <-- din funktion
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tack för ditt köp!')),
                );
              }
            } catch (e) {
              debugPrint('Purchase failed: $e');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Köp misslyckades: $e')),
              );
            }
          },
          child: const Text('Köp 10 min'),
        ),
      ),
    );
  }
}
