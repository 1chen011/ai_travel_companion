import 'package:flutter/material.dart';
import '../../domain/entities/trip_input.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/visit_style.dart';
import '../../domain/entities/travel_intent.dart';
import '../../domain/entities/trip_preferences.dart';
import '../../data/services/ai_trip_service.dart';
import 'trip_result_page.dart';

class TripSetupPage extends StatefulWidget {
  const TripSetupPage({super.key});

  @override
  State<TripSetupPage> createState() => _TripSetupPageState();
}

class _TripSetupPageState extends State<TripSetupPage>
    with SingleTickerProviderStateMixin {
  int _step = 0;
  final int _totalSteps = 9;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  // Step data
  final _destinationCtrl = TextEditingController();
  int _days = 3;
  bool _firstTime = true;
  String _travelWith = 'solo';
  List<String> _interests = [];
  String _transport = 'mixed';
  String _intensity = 'balanced';
  String _budget = 'mid';
  String _timePreference = 'flexible';
  final _mustHaveCtrl = TextEditingController();
  final _avoidCtrl = TextEditingController();

  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(1.0, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _destinationCtrl.dispose();
    _mustHaveCtrl.dispose();
    _avoidCtrl.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (_step < _totalSteps - 1) {
      await _animController.reverse();
      setState(() => _step++);
      _animController.forward();
    } else {
      _generate();
    }
  }

  void _prevStep() async {
    if (_step > 0) {
      await _animController.reverse();
      setState(() => _step--);
      _animController.forward();
    }
  }

  bool _canContinue() {
    if (_step == 0) return _destinationCtrl.text.trim().isNotEmpty;
    if (_step == 3) return _interests.isNotEmpty;
    return true;
  }

  Future<void> _generate() async {
    setState(() => _isGenerating = true);

    try {
      final input = TripInput(
        destination: _destinationCtrl.text.trim(),
        days: _days,
        intent: TripIntent(visitStyle: VisitStyle.mixed),
        preferences: TripPreferences(
          firstTime: _firstTime,
          interests: _interests,
          transport: _transport,
          intensity: _intensity,
          travelWith: _travelWith,
          budget: _budget,
          timePreference: _timePreference,
          mustHave: _mustHaveCtrl.text.trim(),
          avoid: _avoidCtrl.text.trim(),
        ),
      );

      final Trip trip = await AiTripService.generateTrip(input);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TripResultPage(trip: trip)),
      );
    } catch (e) {
      setState(() => _isGenerating = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F2),
      body: SafeArea(
        child: _isGenerating ? _buildGenerating() : _buildStepper(),
      ),
    );
  }

  Widget _buildGenerating() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF2D6A4F),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Planning your trip to\n${_destinationCtrl.text}...',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Our AI is crafting a real itinerary\njust for you',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF888888),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    return Column(
      children: [
        _buildProgressBar(),
        Expanded(
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _buildCurrentStep(),
              ),
            ),
          ),
        ),
        _buildBottomNav(),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (_step > 0)
                GestureDetector(
                  onTap: _prevStep,
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 18, color: Color(0xFF444444)),
                ),
              const Spacer(),
              Text(
                '${_step + 1} / $_totalSteps',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888888),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_step + 1) / _totalSteps,
              minHeight: 5,
              backgroundColor: const Color(0xFFE0DDD8),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF2D6A4F)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _stepDestination();
      case 1:
        return _stepDays();
      case 2:
        return _stepFirstTime();
      case 3:
        return _stepInterests();
      case 4:
        return _stepTravelWith();
      case 5:
        return _stepTransport();
      case 6:
        return _stepIntensity();
      case 7:
        return _stepBudget();
      case 8:
        return _stepFreeText();
      default:
        return const SizedBox();
    }
  }

  // ── STEP 0: Destination ───────────────────────────────────────────────────
  Widget _stepDestination() {
    return _StepWrapper(
      emoji: '✈️',
      title: "Where are you headed?",
      subtitle: "Enter a city, country, or region",
      child: TextField(
        controller: _destinationCtrl,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'e.g. Tokyo, Japan',
          hintStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade400),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: UnderlineInputBorder(
            borderSide:
                BorderSide(color: const Color(0xFF2D6A4F), width: 2),
          ),
        ),
      ),
    );
  }

  // ── STEP 1: Days ─────────────────────────────────────────────────────────
  Widget _stepDays() {
    return _StepWrapper(
      emoji: '📅',
      title: "How many days?",
      subtitle: "We'll build a full day-by-day plan",
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _CircleButton(
            icon: Icons.remove,
            onTap: () => setState(() => _days = (_days - 1).clamp(1, 30)),
          ),
          const SizedBox(width: 32),
          Column(
            children: [
              Text(
                '$_days',
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                _days == 1 ? 'day' : 'days',
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF888888),
                ),
              ),
            ],
          ),
          const SizedBox(width: 32),
          _CircleButton(
            icon: Icons.add,
            onTap: () => setState(() => _days = (_days + 1).clamp(1, 30)),
          ),
        ],
      ),
    );
  }

  // ── STEP 2: First time ────────────────────────────────────────────────────
  Widget _stepFirstTime() {
    return _StepWrapper(
      emoji: '🗺️',
      title: "Have you been before?",
      subtitle: "This helps us pick must-sees vs hidden gems",
      child: Column(
        children: [
          _BigSelectCard(
            label: "First time — show me the classics",
            icon: '🌟',
            selected: _firstTime,
            onTap: () => setState(() => _firstTime = true),
          ),
          const SizedBox(height: 14),
          _BigSelectCard(
            label: "Been before — show me something new",
            icon: '🔍',
            selected: !_firstTime,
            onTap: () => setState(() => _firstTime = false),
          ),
        ],
      ),
    );
  }

  // ── STEP 3: Interests ─────────────────────────────────────────────────────
  Widget _stepInterests() {
    final options = [
      ('food', '🍜', 'Food & Drink'),
      ('shopping', '🛍️', 'Shopping'),
      ('landmarks', '🏛️', 'Landmarks'),
      ('nature', '🌿', 'Nature'),
      ('nightlife', '🌙', 'Nightlife'),
      ('art', '🎨', 'Art & Museums'),
      ('architecture', '🏙️', 'Architecture'),
      ('local', '🏘️', 'Local Life'),
    ];

    return _StepWrapper(
      emoji: '❤️',
      title: "What are you into?",
      subtitle: "Pick everything that sounds good",
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: options.map((o) {
          final selected = _interests.contains(o.$1);
          return GestureDetector(
            onTap: () => setState(() {
              selected ? _interests.remove(o.$1) : _interests.add(o.$1);
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF2D6A4F)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF2D6A4F)
                      : const Color(0xFFE0DDD8),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(o.$2, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    o.$3,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : const Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── STEP 4: Travel with ───────────────────────────────────────────────────
  Widget _stepTravelWith() {
    final options = [
      ('solo', '🧍', 'Solo'),
      ('couple', '👫', 'With partner'),
      ('family', '👨‍👩‍👧', 'With family'),
      ('friends', '👯', 'With friends'),
    ];
    return _StepWrapper(
      emoji: '👥',
      title: "Who are you traveling with?",
      subtitle: "Helps us tailor the experience",
      child: Column(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BigSelectCard(
                    label: o.$3,
                    icon: o.$2,
                    selected: _travelWith == o.$1,
                    onTap: () => setState(() => _travelWith = o.$1),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ── STEP 5: Transport ─────────────────────────────────────────────────────
  Widget _stepTransport() {
    final options = [
      ('walk', '🚶', 'Mostly walking'),
      ('subway', '🚇', 'Subway & public transit'),
      ('car', '🚗', 'Car or taxi'),
      ('mixed', '🗺️', 'Mix of everything'),
    ];
    return _StepWrapper(
      emoji: '🚌',
      title: "How do you get around?",
      subtitle: "We'll build routes that make sense",
      child: Column(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BigSelectCard(
                    label: o.$3,
                    icon: o.$2,
                    selected: _transport == o.$1,
                    onTap: () => setState(() => _transport = o.$1),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ── STEP 6: Pace ──────────────────────────────────────────────────────────
  Widget _stepIntensity() {
    final options = [
      ('relaxed', '😌', 'Relaxed', '2–3 things a day, slow pace'),
      ('balanced', '🙂', 'Balanced', '4–5 things, good mix'),
      ('packed', '🔥', 'Packed', 'Maximize everything'),
    ];
    return _StepWrapper(
      emoji: '⏱️',
      title: "What's your travel pace?",
      subtitle: "How many things do you want each day?",
      child: Column(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BigSelectCard(
                    label: o.$3,
                    icon: o.$2,
                    subtitle: o.$4,
                    selected: _intensity == o.$1,
                    onTap: () => setState(() => _intensity = o.$1),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ── STEP 7: Budget ────────────────────────────────────────────────────────
  Widget _stepBudget() {
    final options = [
      ('budget', '💰', 'Budget', 'Free & affordable options'),
      ('mid', '💳', 'Mid-range', 'Spend on what matters'),
      ('luxury', '✨', 'Luxury', 'Best of the best'),
    ];
    return _StepWrapper(
      emoji: '💸',
      title: "What's your budget like?",
      subtitle: "Affects restaurants, activities, and tips",
      child: Column(
        children: options
            .map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BigSelectCard(
                    label: o.$3,
                    icon: o.$2,
                    subtitle: o.$4,
                    selected: _budget == o.$1,
                    onTap: () => setState(() => _budget = o.$1),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ── STEP 8: Free text ─────────────────────────────────────────────────────
  Widget _stepFreeText() {
    return _StepWrapper(
      emoji: '📝',
      title: "Anything else?",
      subtitle: "Optional — but the more you share, the better",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Must do / must try',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF444444)),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _mustHaveCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'e.g. authentic ramen, visit Shibuya at night',
              hintStyle:
                  TextStyle(fontSize: 14, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE0DDD8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE0DDD8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: Color(0xFF2D6A4F), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Want to avoid anything?',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF444444)),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _avoidCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'e.g. super touristy spots, museums, spicy food',
              hintStyle:
                  TextStyle(fontSize: 14, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE0DDD8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE0DDD8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: Color(0xFF2D6A4F), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final isLast = _step == _totalSteps - 1;
    final canGo = _canContinue();

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: canGo ? _nextStep : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2D6A4F),
            disabledBackgroundColor: const Color(0xFFCCCCCC),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Text(
            isLast ? '✨ Generate my itinerary' : 'Continue',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable Widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StepWrapper extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Widget child;

  const _StepWrapper({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 36),
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF888888),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 36),
          child,
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _BigSelectCard extends StatelessWidget {
  final String label;
  final String icon;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _BigSelectCard({
    required this.label,
    required this.icon,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF4EF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF2D6A4F)
                : const Color(0xFFE0DDD8),
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? const Color(0xFF2D6A4F)
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF2D6A4F), size: 22),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border:
              Border.all(color: const Color(0xFFE0DDD8), width: 1.5),
        ),
        child: Icon(icon, size: 22, color: const Color(0xFF1A1A1A)),
      ),
    );
  }
}