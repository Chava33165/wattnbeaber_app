import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/gamification_profile.dart';
import '../../models/achievement.dart';
import '../../models/leaderboard_entry.dart';
import '../../services/gamification_service.dart';

class GamificationScreen extends StatefulWidget {
  const GamificationScreen({super.key});

  @override
  State<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends State<GamificationScreen> {
  bool _isLoading = true;
  GamificationProfile? _profile;
  List<Achievement> _achievements = [];
  List<LeaderboardEntry> _leaderboard = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final profile = await GamificationService.getProfile();
    final achievements = await GamificationService.getAchievements();
    final leaderboard = await GamificationService.getLeaderboard();

    if (mounted) {
      setState(() {
        _profile = profile;
        _achievements = achievements;
        _leaderboard = leaderboard;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gamificación'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_profile != null) _buildProfileHeader(_profile!),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Logros Desbloqueados'),
                    const SizedBox(height: 12),
                    _buildAchievementsList(),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Tabla de Clasificación'),
                    const SizedBox(height: 12),
                    _buildLeaderboard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildProfileHeader(GamificationProfile profile) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryBlue,
              child: Icon(Icons.emoji_events, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Nivel ${profile.level}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
            Text(
              '${profile.points} Puntos',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: profile.progressToNextLevel,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                color: AppColors.accentYellow,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(profile.progressToNextLevel * 100).toInt()}% para el siguiente nivel',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsList() {
    if (_achievements.isEmpty) {
      return const Center(child: Text('No hay logros disponibles aún.'));
    }
    
    // Filter to show only unlocked or show all with visual distinction? 
    // Spec shows "Logros Desbloqueados" section, implies focusing on what user has.
    // I'll show unlocked first.
    final unlocked = _achievements.where((a) => a.isUnlocked).toList();
    final locked = _achievements.where((a) => !a.isUnlocked).toList();
    final displayList = [...unlocked, ...locked];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayList.length,
        itemBuilder: (context, index) {
          final achievement = displayList[index];
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12),
            child: Card(
              color: achievement.isUnlocked ? Colors.white : Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      achievement.isUnlocked ? Icons.verified : Icons.lock_outline,
                      color: achievement.isUnlocked ? AppColors.accentYellow : Colors.grey,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      achievement.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: achievement.isUnlocked ? Colors.black : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeaderboard() {
    if (_leaderboard.isEmpty) {
      return const Center(child: Text('No hay datos de clasificación.'));
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _leaderboard.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final entry = _leaderboard[index];
          final isTop3 = entry.rank <= 3;
          
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isTop3 ? AppColors.accentYellow : Colors.grey[300],
              foregroundColor: isTop3 ? Colors.white : Colors.black54,
              child: Text('${entry.rank}'),
            ),
            title: Text(
              entry.userName,
              style: TextStyle(
                fontWeight: isTop3 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: Text(
              '${entry.points} pts',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        },
      ),
    );
  }
}
