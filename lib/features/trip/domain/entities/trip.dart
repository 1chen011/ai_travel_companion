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
  final List<Activity> activities;

  ItineraryDay({
    required this.day,
    required this.activities,
  });
}

class Activity {
  final String time;
  final String title;
  final String description;

  Activity({
    required this.time,
    required this.title,
    required this.description,
  });
}