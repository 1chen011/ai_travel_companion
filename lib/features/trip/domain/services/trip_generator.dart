import '../entities/trip.dart';
import '../entities/trip_input.dart';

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

    switch (style) {
      case VisitStyle.landmarksOnly:
        return [
          Activity(
            time: "09:00",
            title: "Iconic Landmark Visit",
            description: "${input.destination} landmark experience",
          ),
          Activity(
            time: "13:00",
            title: "Museum / Culture",
            description: "Learn local history",
          ),
          Activity(
            time: "17:00",
            title: "Sunset View",
            description: "Relax and enjoy scenery",
          ),
        ];

      case VisitStyle.localShops:
        return [
          Activity(
            time: "10:00",
            title: "Local Market",
            description: "Explore hidden local shops",
          ),
          Activity(
            time: "14:00",
            title: "Cafe Hopping",
            description: "Try local coffee culture",
          ),
          Activity(
            time: "18:00",
            title: "Street Exploration",
            description: "Walk around local streets",
          ),
        ];

      case VisitStyle.mixed:
        return [
          Activity(
            time: "09:00",
            title: "Top Attraction",
            description: "Must-see place in ${input.destination}",
          ),
          Activity(
            time: "13:00",
            title: "Food Experience",
            description: "Local cuisine exploration",
          ),
          Activity(
            time: "17:00",
            title: "Free Exploration",
            description: "Flexible discovery time",
          ),
        ];
    }
  }
}