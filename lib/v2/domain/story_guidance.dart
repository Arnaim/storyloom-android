const maxStoryGuidanceLength = 1600;

/// Narrator guidance is never in-world speech or a mechanical action.
String? normalizeStoryGuidance(String? text) {
  final value = text?.trim();
  if (value == null || value.isEmpty) return null;
  if (value.length > maxStoryGuidanceLength || value.contains('\u0000')) {
    throw const FormatException('Story guidance exceeds its limits');
  }
  return value;
}
