import 'dart:convert';
import '../config/api_config.dart';
import '../models/gamification_profile.dart';
import '../models/achievement.dart';
import '../models/leaderboard_entry.dart';
import 'api_service.dart';

class GamificationService {
  static Future<GamificationProfile?> getProfile() async {
    try {
      final response = await ApiService.get(ApiConfig.gamificationProfile);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return GamificationProfile.fromJson(data['data']);
      }
      return null;
    } catch (e) {
      print('Error getting gamification profile: $e');
      return null;
    }
  }

  static Future<List<Achievement>> getAchievements() async {
    try {
      final response = await ApiService.get(ApiConfig.achievements);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final List<dynamic> list = data['data'] ?? [];
        return list.map((json) => Achievement.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting achievements: $e');
      return [];
    }
  }

  static Future<List<LeaderboardEntry>> getLeaderboard() async {
    try {
      final response = await ApiService.get(ApiConfig.leaderboard);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final List<dynamic> list = data['data'] ?? [];
        return list.map((json) => LeaderboardEntry.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting leaderboard: $e');
      return [];
    }
  }
}
