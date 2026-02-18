class Achievement {
  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
  final double progress; // 0.0 to 1.0 or percentage
  final String? iconUrl;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
    required this.progress,
    this.iconUrl,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Logro Desconocido',
      description: json['description'] ?? '',
      isUnlocked: json['is_unlocked'] ?? false,
      progress: (json['progress'] ?? 0.0).toDouble(),
      iconUrl: json['icon_url'],
    );
  }
}
