class Trip {
  final String destination;
  final int days;
  final List<ItineraryDay> itinerary;

  Trip({
    required this.destination,
    required this.days,
    required this.itinerary,
  });
}

class ItineraryDay {
  final int day;
  final String theme;
  final List<Activity> activities;

  ItineraryDay({
    required this.day,
    required this.theme,
    required this.activities,
  });
}

class Activity {
  final String time;
  final String title;
  final String description;
  final String category;

  Activity({
    required this.time,
    required this.title,
    required this.description,
    required this.category,
  });
}