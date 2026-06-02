class TripPreferences {
  final bool firstTime;
  final List<String> interests; // food, shopping, landmarks, nature, nightlife, art, architecture
  final String transport; // walk, subway, car, mixed
  final String intensity; // relaxed, balanced, packed
  final String travelWith; // solo, couple, family, friends
  final String budget; // budget, mid, luxury
  final String timePreference; // earlyBird, nightOwl, flexible
  final String mustHave; // free text
  final String avoid; // free text

  TripPreferences({
    required this.firstTime,
    required this.interests,
    required this.transport,
    required this.intensity,
    required this.travelWith,
    required this.budget,
    required this.timePreference,
    this.mustHave = '',
    this.avoid = '',
  });
}