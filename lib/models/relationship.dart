/// A bounded, per-character relationship state. Trust retains the legacy
/// -100..100 score so old saves and story fork conditions remain compatible.
/// Romance is separate: a trustworthy friend is not automatically a love interest.
class RelationshipProgress {
  RelationshipProgress({
    required double trust,
    required this.romanceEligible,
    double romance = 0,
  })  : trust = _bounded(trust, -100, 100),
        romance = romanceEligible ? _bounded(romance, 0, 100) : 0;

  final double trust;
  final bool romanceEligible;
  final double romance;

  /// Eligibility is authored, not inferred from a model's attraction score.
  /// The verified adult Arcanum cast supports old saves without metadata.
  static bool eligibleFor(Map<String, dynamic> details, {String? arcanumName}) {
    final age = num.tryParse('${details['age'] ?? ''}');
    if (age != null && age < 18) return false;
    if (details['romance_eligible'] == false) return false;
    if (arcanumName != null) {
      const names = {
        'valeria belmont', 'sera wells', 'kira vex', 'elena luminaris',
        'rhea scorched', 'terra blackwood', 'lune starweaver', 'mira frost',
      };
      if (names.contains(arcanumName.trim().toLowerCase())) return true;
    }
    final gender = '${details['gender'] ?? ''}'.trim().toLowerCase();
    return age != null && age >= 18 &&
        (gender == 'female' || gender == 'woman');
  }

  static double _bounded(double value, double min, double max) =>
      value.isFinite ? value.clamp(min, max).toDouble() : 0;

  int get trustLevel {
    if (trust < -25) return 1;
    if (trust < 10) return 2;
    if (trust < 40) return 3;
    if (trust < 75) return 4;
    return 5;
  }

  String get trustLabel => const [
        'Distrustful', 'Cautious', 'Friendly', 'Trusted', 'Deeply bonded',
      ][trustLevel - 1];

  int get romanceLevel {
    if (!romanceEligible || romance < 15) return 0;
    if (romance < 35) return 1;
    if (romance < 55) return 2;
    if (romance < 75) return 3;
    if (romance < 90) return 4;
    return 5;
  }

  String get romanceLabel => const [
        'No romantic interest', 'Interested', 'Crush', 'Affection',
        'In love', 'Head over heels',
      ][romanceLevel];

  /// Call once per NPC per accepted narrative, never on mere reload or
  /// generation attempts. Keep trust and romance independent and bounded.
  /// A positive romantic change requires a meaningful established connection;
  /// the caller/analysis must supply narrative evidence for a nonzero delta.
  /// An existing romance can still regress even when trust is low.
  RelationshipProgress apply({
    double trustDelta = 0,
    double romanceDelta = 0,
  }) {
    final nextTrust = trust + _bounded(trustDelta, -40, 40);
    final allowed = romanceEligible &&
        (romanceDelta <= 0 || trustLevel >= 3);
    final change = allowed ? _bounded(romanceDelta, -10, 10) : 0.0;
    return RelationshipProgress(
      trust: nextTrust,
      romanceEligible: romanceEligible,
      romance: romance + change,
    );
  }

  /// Existing saves have no romance score and start at zero. Use an existing
  /// NPC details map so export/import and snapshots retain the value without
  /// changing the database schema.
  factory RelationshipProgress.fromDetails({
    required double trust,
    required bool romanceEligible,
    required Map<String, dynamic> details,
  }) =>
      RelationshipProgress(
        trust: trust,
        romanceEligible: romanceEligible,
        romance: details['_romance_score'] is num
            ? (details['_romance_score'] as num).toDouble()
            : 0,
      );

  Map<String, dynamic> saveDetails(Map<String, dynamic> details) => {
        ...details,
        '_romance_score': romance,
      };
}
