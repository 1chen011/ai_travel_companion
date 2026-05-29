import 'travel_intent.dart';

class TripInput {
  final String destination;
  final int days;
  final TripIntent intent;

  TripInput({
    required this.destination,
    required this.days,
    required this.intent,
  });
}