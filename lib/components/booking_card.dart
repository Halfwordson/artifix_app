// lib/components/booking_card.dart
import 'package:flutter/material.dart';
import 'package:artifix_app/models/booking.dart';
import 'package:artifix_app/models/booking_status.dart';
import 'package:artifix_app/components/status_chip.dart';
import 'package:artifix_app/utils/date_formatting.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onHandle;
  final VoidCallback? onDelete;
  final VoidCallback? onClaim;

  const BookingCard({
    super.key,
    required this.booking,
    this.onHandle,
    this.onDelete,
    this.onClaim,
  });

  // StatusChip används istället

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // StatusChip hanterar färg/label

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titel + Statusbadge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.title ?? 'Ingen titel',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                StatusChip(status: booking.status ?? BookingStatus.available),
              ],
            ),
            const SizedBox(height: 4),
            // Beskrivning
            if (booking.description != null &&
                booking.description!.isNotEmpty)
              Text(
                booking.description!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colorScheme.onSurface.withOpacity(0.85)),
              ),
            const SizedBox(height: 8),
            // Datum
            if (booking.date != null)
              Text(
                '📅 ${DateFormatting.formatDate(booking.date!)}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colorScheme.onSurface.withOpacity(0.6)),
              ),
          if ((booking.assignedTo ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '👤 Tilldelad: ${booking.assignedToEmail ?? booking.assignedTo}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colorScheme.onSurface.withOpacity(0.6)),
              ),
            ),
            const SizedBox(height: 8),
            // Actions
            Row(
              children: [
                if (onClaim != null)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.task_alt, size: 18),
                    label: const Text('Ta uppdrag'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.secondary,
                      foregroundColor: colorScheme.onSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onPressed: onClaim,
                  ),
                if (onClaim != null && (onHandle != null || onDelete != null))
                  const SizedBox(width: 8),
                if (onHandle != null)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Markera hanterad'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onPressed: onHandle,
                  ),
                if (onDelete != null)
                  const SizedBox(width: 8),
                if (onDelete != null)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Ta bort'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onPressed: onDelete,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
