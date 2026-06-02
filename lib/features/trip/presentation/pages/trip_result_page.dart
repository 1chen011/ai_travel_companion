import 'package:flutter/material.dart';
import '../../domain/entities/trip.dart';

class TripResultPage extends StatelessWidget {
  final Trip trip;
  const TripResultPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _DayCard(day: trip.itinerary[index]),
                childCount: trip.itinerary.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        color: const Color(0xFF2D6A4F),
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.of(context).padding.top + 20,
          24,
          32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Row(
                children: [
                  Icon(Icons.arrow_back_ios_new_rounded,
                      size: 16, color: Colors.white70),
                  SizedBox(width: 4),
                  Text('Back',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your Trip to',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              trip.destination,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${trip.days} ${trip.days == 1 ? 'day' : 'days'} · ${trip.itinerary.fold(0, (sum, d) => sum + d.activities.length)} activities',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final ItineraryDay day;
  const _DayCard({required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E5E0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0EDE8), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D6A4F),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '${day.day}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day ${day.day}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF888888),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (day.theme.isNotEmpty)
                        Text(
                          day.theme,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Activities
          ...day.activities.asMap().entries.map((entry) {
            final isLast = entry.key == day.activities.length - 1;
            return _ActivityTile(
              activity: entry.value,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final Activity activity;
  final bool isLast;

  const _ActivityTile({required this.activity, required this.isLast});

  Color _categoryColor(String category) {
    switch (category) {
      case 'food':
        return const Color(0xFFE8633A);
      case 'shopping':
        return const Color(0xFF7B5EA7);
      case 'landmark':
        return const Color(0xFF2D6A4F);
      case 'nature':
        return const Color(0xFF4A9B6F);
      case 'nightlife':
        return const Color(0xFF1A1A4E);
      case 'art':
        return const Color(0xFFD4845A);
      case 'transport':
        return const Color(0xFF888888);
      default:
        return const Color(0xFF2D6A4F);
    }
  }

  String _categoryEmoji(String category) {
    switch (category) {
      case 'food':
        return '🍽️';
      case 'shopping':
        return '🛍️';
      case 'landmark':
        return '🏛️';
      case 'nature':
        return '🌿';
      case 'nightlife':
        return '🌙';
      case 'art':
        return '🎨';
      case 'transport':
        return '🚌';
      default:
        return '📍';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(activity.category);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, isLast ? 20 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time + line
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text(
                  activity.time,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF888888),
                    letterSpacing: 0.5,
                  ),
                ),
                if (!isLast)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 1,
                    height: 60,
                    color: const Color(0xFFE8E5E0),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_categoryEmoji(activity.category),
                        style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        activity.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  activity.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF666666),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    activity.category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}