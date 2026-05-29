import 'dart:convert';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_input.dart';
import '../../domain/entities/visit_style.dart';

class AiTripService {
  static Future<Trip> generateTrip(TripInput input) async {
    // Step 1: simulate AI delay
    await Future.delayed(const Duration(seconds: 1));

    // Step 2: fake "AI response JSON"
    final fakeJson = _buildFakeAIResponse(input);

    // Step 3: convert to Trip model
    return _parseTrip(fakeJson, input);
  }

  static Map<String, dynamic> _buildFakeAIResponse(TripInput input) {
    return {
      "destination": input.destination,
      "days": input.days,
      "itinerary": List.generate(input.days, (day) {
        return {
          "day": day + 1,
          "activities": _generateActivities(input.intent.visitStyle),
        };
      }),
    };
  }

  static List<Map<String, String>> _generateActivities(VisitStyle style) {
    switch (style) {
      case VisitStyle.landmarksOnly:
        return [
          {
            "time": "09:00",
            "title": "AI Landmark Tour",
            "description": "Top iconic place visit"
          },
          {
            "time": "13:00",
            "title": "Cultural Site",
            "description": "Museum & history exploration"
          },
          {
            "time": "17:00",
            "title": "Sunset Point",
            "description": "Best scenic view"
          },
        ];

      case VisitStyle.localShops:
        return [
          {
            "time": "10:00",
            "title": "Hidden Local Market",
            "description": "AI-picked local gems"
          },
          {
            "time": "14:00",
            "title": "Cafe Route",
            "description": "Best coffee spots nearby"
          },
          {
            "time": "18:00",
            "title": "Street Walk",
            "description": "Local street exploration"
          },
        ];

      case VisitStyle.mixed:
        return [
          {
            "time": "09:00",
            "title": "Main Attraction",
            "description": "Must-see destination spot"
          },
          {
            "time": "13:00",
            "title": "Food Experience",
            "description": "Local cuisine discovery"
          },
          {
            "time": "17:00",
            "title": "Free Exploration",
            "description": "AI flexible suggestion"
          },
        ];
    }
  }

  static Trip _parseTrip(
    Map<String, dynamic> json,
    TripInput input,
  ) {
    return Trip(
      destination: json["destination"],
      days: json["days"],
      itinerary: (json["itinerary"] as List).map((day) {
        return ItineraryDay(
          day: day["day"],
          activities: (day["activities"] as List).map((a) {
            return Activity(
              time: a["time"],
              title: a["title"],
              description: a["description"],
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}