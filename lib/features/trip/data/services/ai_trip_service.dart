import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_input.dart';
import '../../../../configuration/env.dart';

class AiTripService {
  static const _apiUrl = 'https://api.openai.com/v1/chat/completions';

  static Future<Trip> generateTrip(TripInput input) async {
    final prompt = _buildHumanPrompt(input);

    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${Env.openAIKey}',
      },
      body: jsonEncode({
        'model': 'gpt-4o',
        'max_tokens': 4096,
        'messages': [
          {
            'role': 'system',
            'content': '''You are an expert travel planner who gives detailed, realistic itineraries.
You always respond with ONLY valid JSON — no markdown, no explanation, no code fences.
Use real place names, real restaurants, real landmarks that actually exist.
Structure your response exactly as:
{
  "destination": "string",
  "days": number,
  "itinerary": [
    {
      "day": 1,
      "theme": "short theme for this day e.g. Old Town & Street Food",
      "activities": [
        {
          "time": "09:00",
          "title": "Real Place Name",
          "description": "2-3 sentences: what it is, why it fits this traveler, what to do/eat/see there",
          "category": "food | landmark | shopping | nature | transport | rest"
        }
      ]
    }
  ]
}'''
          },
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenAI API error ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final text = data['choices'][0]['message']['content'] as String;

    final tripJson = jsonDecode(text);
    return _parseTrip(tripJson);
  }

  static String _buildHumanPrompt(TripInput input) {
    final p = input.preferences;
    final dest = input.destination;
    final days = input.days;

    final experienceText = p.firstTime
        ? "I've never been to $dest before"
        : "I've visited $dest once or twice but I'm not super familiar with it";

    final companionText = switch (p.travelWith) {
      'solo' => "I'm traveling solo",
      'couple' => "I'm going with my partner",
      'family' => "I'm traveling with family (including kids)",
      'friends' => "I'm going with a group of friends",
      _ => "I'm traveling solo",
    };

    final interestMap = {
      'food': 'local food and restaurants',
      'shopping': 'shopping and markets',
      'landmarks': 'famous landmarks and sightseeing',
      'nature': 'nature, parks and outdoor spaces',
      'nightlife': 'nightlife and bars',
      'art': 'art galleries and museums',
      'architecture': 'architecture and city exploration',
      'local': 'local neighbourhood life',
    };
    final interestList = p.interests.map((i) => interestMap[i] ?? i).toList();
    final interestText = interestList.isEmpty
        ? 'a mix of things'
        : interestList.length == 1
            ? interestList.first
            : '${interestList.sublist(0, interestList.length - 1).join(', ')} and ${interestList.last}';

    final transportText = switch (p.transport) {
      'walk' => 'mostly on foot',
      'subway' => 'using the subway and public transit',
      'car' => 'by car or taxi',
      'mixed' => 'a mix of walking, subway and taxi',
      _ => 'using public transit',
    };

    final paceText = switch (p.intensity) {
      'relaxed' => "I prefer a relaxed pace — maybe 2 to 3 things a day, with time to sit and soak it in",
      'balanced' => "I want a balanced pace — around 4 things a day, not rushed but not idle",
      'packed' => "I like to pack my days — I want to see and do as much as possible",
      _ => "I want a balanced pace",
    };

    final budgetText = switch (p.budget) {
      'budget' => "I'm on a budget — prefer affordable or free options",
      'mid' => "I'm mid-range — happy to spend on good food or experiences but not splurging",
      'luxury' => "budget isn't a concern — I want the best experience possible",
      _ => "I'm mid-range",
    };

    final timeText = switch (p.timePreference) {
      'earlyBird' => "I'm an early riser so I like to start before 9am",
      'nightOwl' => "I tend to start slow in the morning but I love evening and nighttime activities",
      'flexible' => "I'm flexible with timing",
      _ => "I'm flexible with timing",
    };

    final mustHaveText = p.mustHave.trim().isNotEmpty
        ? " One thing I really want to do or try: ${p.mustHave.trim()}."
        : '';
    final avoidText = p.avoid.trim().isNotEmpty
        ? " Please avoid or skip: ${p.avoid.trim()}."
        : '';

    return '''Hi! I'm planning a trip to $dest for $days ${days == 1 ? 'day' : 'days'}. $experienceText. $companionText.

I'm really into $interestText. I'll be getting around $transportText. $paceText. $budgetText. $timeText.$mustHaveText$avoidText

Can you create a detailed day-by-day itinerary for me? Use real place names, include opening times or tips where relevant, and make each day feel like a logical route so I'm not backtracking. Give me ${days == 1 ? '1 full day' : '$days full days'} worth of plans.''';
  }

  static Trip _parseTrip(Map<String, dynamic> json) {
    return Trip(
      destination: json['destination'] as String,
      days: json['days'] as int,
      itinerary: (json['itinerary'] as List).map((day) {
        return ItineraryDay(
          day: day['day'] as int,
          theme: day['theme'] as String? ?? '',
          activities: (day['activities'] as List).map((a) {
            return Activity(
              time: a['time'] as String,
              title: a['title'] as String,
              description: a['description'] as String,
              category: a['category'] as String? ?? 'landmark',
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}