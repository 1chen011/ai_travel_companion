import 'travel_intent.dart';
import 'trip_preferences.dart';

class TripInput {
  final String destination;
  final int days;
  final TripIntent intent;
  final TripPreferences preferences;

  TripInput({
    required this.destination,
    required this.days,
    required this.intent,
    required this.preferences,
  });
}