import 'package:flutter/material.dart';
import '../../domain/entities/trip.dart';

class TripResultPage extends StatelessWidget {
  final Trip trip;

  const TripResultPage({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Trip")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "📍 ${trip.destination}",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text("🗓️ ${trip.days} days"),
          const SizedBox(height: 20),

          ...trip.itinerary.map((day) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Day ${day.day}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    ...day.activities.map((a) {
                      return ListTile(
                        title: Text("${a.time} - ${a.title}"),
                        subtitle: Text(a.description),
                      );
                    }),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}