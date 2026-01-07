import 'package:flutter/material.dart';
import 'package:artifix_app/models/interest.dart';

class InterestCard extends StatelessWidget {
  final Interest interest;
  final VoidCallback? onHandle;

  const InterestCard({
    super.key,
    required this.interest,
    this.onHandle,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: interest.isHandled ? 0.5 : 1.0,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(interest.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('📧 ${interest.email}'),
              Text('📞 ${interest.phone}'),
              const SizedBox(height: 6),
              Text(interest.description),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        interest.isHandled ? Icons.check_circle : Icons.hourglass_empty,
                        color: interest.isHandled ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        interest.isHandled ? 'Hanterad' : 'Ej hanterad',
                        style: TextStyle(
                          color: interest.isHandled ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (!interest.isHandled && onHandle != null)
                    ElevatedButton(
                      onPressed: onHandle,
                      child: const Text('Markera som hanterad'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
