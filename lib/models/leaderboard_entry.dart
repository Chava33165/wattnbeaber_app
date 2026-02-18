class LeaderboardEntry {
  final String userId;
  final String userName;
  final int points;
  final int rank;
  final String? avatarUrl;

  LeaderboardEntry({
    required this.userId,
    required this.userName,
    required this.points,
    required this.rank,
    this.avatarUrl,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['user_id']?.toString() ?? '',
      userName: json['name'] ?? 'Usuario',
      points: json['points'] ?? 0,
      rank: json['rank'] ?? 0,
      avatarUrl: json['avatar_url'],
    );
  }
}
