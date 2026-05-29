import '../entities/trip.dart';
import '../entities/trip_input.dart';
import '../entities/visit_style.dart';

class TripGenerator {
  static Trip generate(TripInput input) {
    return Trip(
      destination: input.destination,
      days: input.days,
      itinerary: List.generate(
        input.days,
        (index) => _generateDay(input, index + 1),
      ),
    );
  }

  static ItineraryDay _generateDay(TripInput input, int day) {
    return ItineraryDay(
      day: day,
      activities: _generateActivities(input, day),
    );
  }

  static List<Activity> _generateActivities(TripInput input, int day) {
    final style = input.intent.visitStyle;

    final baseTimeSlots = [
      ("09:00", "Morning Activity"),
      ("13:00", "Afternoon Activity"),
      ("17:00", "Evening Activity"),
    ];

    switch (style) {
      case VisitStyle.landmarksOnly:
        return baseTimeSlots.map((t) {
          return Activity(
            time: t.$1,
            title: "Iconic Landmark Visit",
            description: "${input.destination} famous spot experience",
          );
        }).toList();

      case VisitStyle.localShops:
        return baseTimeSlots.map((t) {
          return Activity(
            time: t.$1,
            title: "Local Exploration",
            description: "Discover hidden gems in ${input.destination}",
          );
        }).toList();

      case VisitStyle.mixed:
        return baseTimeSlots.map((t) {
          return Activity(
            time: t.$1,
            title: t.$2,
            description: "Experience ${input.destination} lifestyle",
          );
        }).toList();
    }
  }
}