import 'json_value.dart';

enum SocialSignal {
  conversation, gratitude, apology, encouragement, insult,
  help, keptPromise, sharedSuccess, betrayal, threat, competition,
  jealousy, respectedBoundary, expressInterest, declineInterest, reopenInterest,
}

enum RomanticStance { neutral, interested, declined }

/// An explicit player-selected gesture. Free-form dialogue remains neutral
/// unless a later, separately validated event supplies stronger evidence.
enum SocialGesture { thank, apologize, encourage, insult, expressInterest, declineInterest, reopenInterest }

String gestureText(SocialGesture gesture) => switch (gesture) {
  SocialGesture.thank => 'Thank you.',
  SocialGesture.apologize => 'I am sorry.',
  SocialGesture.encourage => 'I believe you can do it.',
  SocialGesture.insult => 'That was foolish.',
  SocialGesture.expressInterest => 'I am interested in getting to know you romantically.',
  SocialGesture.declineInterest => 'I do not want a romantic relationship with you.',
  SocialGesture.reopenInterest => 'I am willing to reconsider a romantic relationship.',
};

int socialPercent(Object? raw, String field) {
  final value = requireInt(raw, field);
  if (value > 100) throw FormatException('Invalid $field');
  return value;
}

/// Authored trait knobs; defaults are conservative, never inferred from
/// gender, occupation, genre, or a free-form personality description.
final class SocialTraits {
  SocialTraits({
    int openness = 50, int warmth = 50, int caution = 50,
    int forgiveness = 50, int competitiveness = 50, int romancePace = 50,
    this.romanceEnabled = true,
  }) : openness = socialPercent(openness, 'openness'),
       warmth = socialPercent(warmth, 'warmth'),
       caution = socialPercent(caution, 'caution'),
       forgiveness = socialPercent(forgiveness, 'forgiveness'),
       competitiveness = socialPercent(competitiveness, 'competitiveness'),
       romancePace = socialPercent(romancePace, 'romance pace');

  final int openness, warmth, caution, forgiveness, competitiveness, romancePace;
  final bool romanceEnabled;

  Map<String, Object?> toJson() => {
    'openness': openness, 'warmth': warmth, 'caution': caution,
    'forgiveness': forgiveness, 'competitiveness': competitiveness,
    'romancePace': romancePace, 'romanceEnabled': romanceEnabled,
  };

  factory SocialTraits.fromJson(Object? raw) {
    final data = jsonObject(raw);
    if (data.containsKey('romanceEnabled') && data['romanceEnabled'] is! bool) {
      throw const FormatException('Invalid romance preference');
    }
    return SocialTraits(
      openness: socialPercent(data['openness'] ?? 50, 'openness'),
      warmth: socialPercent(data['warmth'] ?? 50, 'warmth'),
      caution: socialPercent(data['caution'] ?? 50, 'caution'),
      forgiveness: socialPercent(data['forgiveness'] ?? 50, 'forgiveness'),
      competitiveness: socialPercent(data['competitiveness'] ?? 50, 'competitiveness'),
      romancePace: socialPercent(data['romancePace'] ?? 50, 'romance pace'),
      romanceEnabled: data['romanceEnabled'] as bool? ?? true,
    );
  }
}

/// Policy inputs are embedded in the event for deterministic historical replay.
/// The repository independently derives them from the saved scenario revision.
final class SocialPolicy {
  SocialPolicy({required this.traits, required int compatibility, required this.romanceEligible})
      : compatibility = socialPercent(compatibility, 'compatibility');
  final SocialTraits traits;
  final int compatibility;
  final bool romanceEligible;
  Map<String, Object?> toJson() => {
    'traits': traits.toJson(), 'compatibility': compatibility,
    'romanceEligible': romanceEligible,
  };
  factory SocialPolicy.fromJson(Object? raw) {
    final data = jsonObject(raw);
    if (data['romanceEligible'] is! bool) throw const FormatException('Invalid romance eligibility');
    return SocialPolicy(traits: SocialTraits.fromJson(data['traits']),
      compatibility: socialPercent(data['compatibility'], 'compatibility'),
      romanceEligible: data['romanceEligible'] as bool);
  }
}

/// A directional event: from experiences/evaluates the action of to.
/// Interest and boundaries describe from's own explicitly selected stance.
final class SocialInteraction {
  SocialInteraction({
    required String from, required String to, required this.signal,
    required int revision, required String evidenceId, required this.policy,
  }) : from = requireText(from, 'social observer'),
       to = requireText(to, 'social counterpart'),
       revision = requireInt(revision, 'social revision', min: 1),
       evidenceId = requireText(evidenceId, 'social evidence') {
    if (from == to || evidenceId.length > 512) {
      throw const FormatException('Invalid social interaction');
    }
  }
  final String from, to, evidenceId;
  final SocialSignal signal;
  final int revision;
  final SocialPolicy policy;
  String get key => canonicalJson([from, to]);

  Map<String, Object?> toJson() => {
    'from': from, 'to': to, 'signal': signal.name, 'revision': revision,
    'evidenceId': evidenceId, 'policy': policy.toJson(),
  };
  factory SocialInteraction.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return SocialInteraction(
      from: requireText(data['from'], 'from'), to: requireText(data['to'], 'to'),
      signal: SocialSignal.values.byName(requireText(data['signal'], 'signal')),
      revision: requireInt(data['revision'], 'revision', min: 1),
      evidenceId: requireText(data['evidenceId'], 'evidence'),
      policy: SocialPolicy.fromJson(data['policy']),
    );
  }
}

/// Optional metadata keeps M1-M5 relationship serialization unchanged.
final class SocialProgress {
  SocialProgress({
    required int firstMinute, required int lastMinute, required int lastRevision,
    required int lastFamiliarityMinute, required int positiveExperiences,
    required String lastEvidenceId, required this.lastSignal,
    required this.stance, this.lastPositiveMinute,
  }) : firstMinute = requireInt(firstMinute, 'first encounter'),
       lastMinute = requireInt(lastMinute, 'last encounter'),
       lastRevision = requireInt(lastRevision, 'social revision', min: 1),
       lastFamiliarityMinute = requireInt(lastFamiliarityMinute, 'familiarity minute'),
       positiveExperiences = requireInt(positiveExperiences, 'positive experiences'),
       lastEvidenceId = requireText(lastEvidenceId, 'social evidence') {
    final positive = lastPositiveMinute;
    if (lastMinute < firstMinute || lastFamiliarityMinute < firstMinute ||
        lastFamiliarityMinute > lastMinute ||
        (positive != null && (positive < firstMinute || positive > lastMinute)) ||
        positiveExperiences > 1000000) {
      throw const FormatException('Invalid relationship chronology');
    }
  }
  final int firstMinute, lastMinute, lastRevision, lastFamiliarityMinute, positiveExperiences;
  final int? lastPositiveMinute;
  final String lastEvidenceId;
  final SocialSignal lastSignal;
  final RomanticStance stance;

  Map<String, Object?> toJson() => {
    'firstMinute': firstMinute, 'lastMinute': lastMinute,
    'lastRevision': lastRevision, 'lastFamiliarityMinute': lastFamiliarityMinute,
    'positiveExperiences': positiveExperiences, 'lastEvidenceId': lastEvidenceId,
    'lastSignal': lastSignal.name, 'stance': stance.name,
    'lastPositiveMinute': ?lastPositiveMinute,
  };
  factory SocialProgress.fromJson(Object? raw) {
    final data = jsonObject(raw);
    return SocialProgress(
      firstMinute: requireInt(data['firstMinute'], 'first minute'),
      lastMinute: requireInt(data['lastMinute'], 'last minute'),
      lastRevision: requireInt(data['lastRevision'], 'last revision', min: 1),
      lastFamiliarityMinute: requireInt(data['lastFamiliarityMinute'], 'familiarity minute'),
      positiveExperiences: requireInt(data['positiveExperiences'], 'positive experiences'),
      lastEvidenceId: requireText(data['lastEvidenceId'], 'evidence'),
      lastSignal: SocialSignal.values.byName(requireText(data['lastSignal'], 'signal')),
      stance: RomanticStance.values.byName(requireText(data['stance'], 'stance')),
      lastPositiveMinute: data['lastPositiveMinute'] as int?,
    );
  }
}
