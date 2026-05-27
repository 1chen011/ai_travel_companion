import 'package:flutter/material.dart';

class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key});

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final destinationController = TextEditingController();
  final daysController = TextEditingController();

  void generateTrip() {
    final destination = destinationController.text;
    final days = int.tryParse(daysController.text) ?? 1;

    print("Generate trip: $destination, $days days");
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
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: daysController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Days",
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: generateTrip,
              child: const Text("Generate Trip"),
            ),
          ],
        ),
      ),
    );
  }
}