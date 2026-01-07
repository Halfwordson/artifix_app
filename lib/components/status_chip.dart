import 'package:flutter/material.dart';
import 'package:artifix_app/models/booking_status.dart';

class StatusChip extends StatelessWidget {
  final BookingStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    return Chip(
      label: Text(status.displayLabel),
      visualDensity: VisualDensity.compact,
      backgroundColor: color.withOpacity(0.12),
      side: BorderSide(color: color, width: 0.6),
    );
  }
}


