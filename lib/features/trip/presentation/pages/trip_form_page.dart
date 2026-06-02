import 'package:flutter/material.dart';

import '../../domain/entities/trip_input.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/visit_style.dart';
import '../../domain/entities/travel_intent.dart';
import '../../domain/entities/trip_preferences.dart';

import '../../data/services/ai_trip_service.dart';
import 'trip_result_page.dart';

class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key});

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final destinationController = TextEditingController();
  final daysController = TextEditingController();

  VisitStyle selectedStyle = VisitStyle.mixed;

  bool isLoading = false;

  void generateTrip() async {
    setState(() => isLoading = true);

    final input = TripInput(
      destination: destinationController.text,
      days: int.tryParse(daysController.text) ?? 1,
      intent: TripIntent(visitStyle: selectedStyle),

      preferences: TripPreferences(
        firstTime: true,
        interests: [],
        transport: "walk",
        intensity: "balanced",
      ),
    );

    final Trip trip = await AiTripService.generateTrip(input);

    if (!mounted) return;

    setState(() => isLoading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TripResultPage(trip: trip),
      ),
    );
  }

  @override
  void dispose() {
    destinationController.dispose();
    daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Plan Your Trip")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: destinationController,
              decoration: const InputDecoration(
                labelText: "Destination",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: daysController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Days",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<VisitStyle>(
              value: selectedStyle,
              decoration: const InputDecoration(
                labelText: "Travel Style",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: VisitStyle.landmarksOnly,
                  child: Text("Landmarks"),
                ),
                DropdownMenuItem(
                  value: VisitStyle.localShops,
                  child: Text("Local Shops"),
                ),
                DropdownMenuItem(
                  value: VisitStyle.mixed,
                  child: Text("Mixed"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedStyle = value!;
                });
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : generateTrip,
                child: isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Generate Trip"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}