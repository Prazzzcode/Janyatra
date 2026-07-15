/// Categories an operator can actually act on. Deliberately few: a taxonomy a
/// dispatcher cannot hold in their head is one they will ignore.
enum ComplaintCategory {
  recklessDriving,
  driverBehaviour,
  overcharging,
  overcrowding,
  vehicleCondition,
  harassment,
  routeDeviation,
  other,
}

extension ComplaintCategoryExt on ComplaintCategory {
  String get label => switch (this) {
        ComplaintCategory.recklessDriving => 'Reckless driving',
        ComplaintCategory.driverBehaviour => 'Driver behaviour',
        ComplaintCategory.overcharging => 'Overcharging',
        ComplaintCategory.overcrowding => 'Overcrowding',
        ComplaintCategory.vehicleCondition => 'Vehicle condition',
        ComplaintCategory.harassment => 'Harassment',
        ComplaintCategory.routeDeviation => 'Route deviation',
        ComplaintCategory.other => 'Other',
      };

  String get labelNe => switch (this) {
        ComplaintCategory.recklessDriving => 'लापरवाह चालन',
        ComplaintCategory.driverBehaviour => 'चालकको व्यवहार',
        ComplaintCategory.overcharging => 'बढी भाडा',
        ComplaintCategory.overcrowding => 'भीडभाड',
        ComplaintCategory.vehicleCondition => 'सवारीको अवस्था',
        ComplaintCategory.harassment => 'दुर्व्यवहार',
        ComplaintCategory.routeDeviation => 'बाटो परिवर्तन',
        ComplaintCategory.other => 'अन्य',
      };

  /// Harassment and reckless driving are safety matters — they must not sit in
  /// a queue behind a torn seat.
  bool get isUrgent =>
      this == ComplaintCategory.harassment ||
      this == ComplaintCategory.recklessDriving;
}

class ComplaintAnalysis {
  final ComplaintCategory category;
  final double confidence;
  final List<String> matched;

  const ComplaintAnalysis({
    required this.category,
    required this.confidence,
    this.matched = const [],
  });

  bool get isUrgent => category.isUrgent;
}

/// Categorises a free-text complaint on-device.
///
/// The spec asks for exactly this: a passenger writes "driver was speeding and
/// rude" and the system files it as reckless driving + driver behaviour. Keyword
/// scoring rather than a model call, so it works on a ₨6,000 phone with no
/// signal, and so the same category is produced every time — an operator's
/// backlog cannot be at the mercy of a sampling temperature.
class ComplaintAnalyzer {
  const ComplaintAnalyzer();

  static const _lexicon = <ComplaintCategory, List<String>>{
    ComplaintCategory.recklessDriving: [
      'speed', 'speeding', 'fast', 'rash', 'reckless', 'dangerous', 'overtake',
      'brake', 'red light', 'signal jump', 'drunk', 'race', 'racing',
      'तेज', 'लापरवाह', 'खतरनाक',
    ],
    ComplaintCategory.driverBehaviour: [
      'rude', 'shout', 'shouting', 'abuse', 'abusive', 'argue', 'refused',
      'refuse', 'impolite', 'behaviour', 'behavior', 'misbehav', 'smoking',
      'phone while driving', 'अभद्र', 'दुर्व्यवहार', 'कराए',
    ],
    ComplaintCategory.overcharging: [
      'overcharge', 'charged more', 'extra money', 'wrong fare', 'too much',
      'cheated', 'no change', 'double charge', 'बढी भाडा', 'ठगी',
    ],
    ComplaintCategory.overcrowding: [
      'crowd', 'crowded', 'packed', 'full', 'no space', 'squeeze', 'stuffed',
      'overload', 'भीड', 'खचाखच',
    ],
    ComplaintCategory.vehicleCondition: [
      'dirty', 'broken', 'seat', 'smell', 'noise', 'smoke', 'window', 'door',
      'unsafe vehicle', 'old bus', 'फोहोर', 'बिग्रिएको',
    ],
    ComplaintCategory.harassment: [
      'harass', 'touch', 'inappropriate', 'stare', 'stalk', 'grope', 'molest',
      'uncomfortable', 'unsafe', 'threat', 'छेडखानी', 'असुरक्षित',
    ],
    ComplaintCategory.routeDeviation: [
      'wrong route', 'different route', 'skipped stop', 'did not stop',
      'detour', 'deviate', 'बाटो', 'रोकेन',
    ],
  };

  ComplaintAnalysis analyze(String text) {
    final t = text.toLowerCase();
    if (t.trim().isEmpty) {
      return const ComplaintAnalysis(
        category: ComplaintCategory.other,
        confidence: 0,
      );
    }

    final scores = <ComplaintCategory, List<String>>{};
    for (final entry in _lexicon.entries) {
      final hits = entry.value.where(t.contains).toList();
      if (hits.isNotEmpty) scores[entry.key] = hits;
    }

    if (scores.isEmpty) {
      return const ComplaintAnalysis(
        category: ComplaintCategory.other,
        confidence: 0,
      );
    }

    // Most keyword hits wins; a safety category breaks a tie, because the cost
    // of under-triaging harassment is far higher than of over-triaging it.
    final ranked = scores.entries.toList()
      ..sort((a, b) {
        final byHits = b.value.length.compareTo(a.value.length);
        if (byHits != 0) return byHits;
        if (a.key.isUrgent && !b.key.isUrgent) return -1;
        if (b.key.isUrgent && !a.key.isUrgent) return 1;
        return 0;
      });

    final best = ranked.first;
    final total = scores.values.fold<int>(0, (s, v) => s + v.length);

    return ComplaintAnalysis(
      category: best.key,
      confidence: best.value.length / total,
      matched: best.value,
    );
  }

  /// Every category the text touches, urgent first — a complaint is often two
  /// things at once ("speeding and rude").
  List<ComplaintCategory> allCategories(String text) {
    final t = text.toLowerCase();
    final hits = <ComplaintCategory>[];
    for (final entry in _lexicon.entries) {
      if (entry.value.any(t.contains)) hits.add(entry.key);
    }
    hits.sort((a, b) {
      if (a.isUrgent && !b.isUrgent) return -1;
      if (b.isUrgent && !a.isUrgent) return 1;
      return 0;
    });
    return hits;
  }
}
