import 'package:flutter_test/flutter_test.dart';
import 'package:artifix_app/models/booking_status.dart';

void main() {
  test('fromString maps known statuses', () {
    expect(BookingStatus.fromString('available'), BookingStatus.available);
    expect(BookingStatus.fromString('handled'), BookingStatus.handled);
    expect(BookingStatus.fromString('cancelled'), BookingStatus.cancelled);
    expect(BookingStatus.fromString('in_progress'), BookingStatus.inProgress);
  });

  test('fromString falls back to available on unknown', () {
    expect(BookingStatus.fromString('weird'), BookingStatus.available);
    expect(BookingStatus.fromString(null), BookingStatus.available);
  });
}


