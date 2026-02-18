class GamificationProfile {
  final int points;
  final int level;
  final int rank;
  final List<String> streaks;
  final double progressToNextLevel; // Calculated or from API (0.0 to 1.0)

  GamificationProfile({
    required this.points,
    required this.level,
    required this.rank,
    required this.streaks,
    this.progressToNextLevel = 0.0,
  });

  factory GamificationProfile.fromJson(Map<String, dynamic> json) {
    return GamificationProfile(
      points: json['points'] ?? 0,
      level: json['level'] ?? 1,
      rank: json['rank'] ?? 0,
      streaks: List<String>.from(json['streaks'] ?? []),
      progressToNextLevel: (json['progress'] ?? 0.0).toDouble(),
    );
  }
}
