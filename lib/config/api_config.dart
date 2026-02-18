class ApiConfig {
  // URL de tu backend (cambia según necesites)
  static const String baseUrl = 'http://100.69.129.83:3000/api/v1';
  
  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/profile';
  
  static const String devices = '/devices';
  static const String deviceStats = '/devices/stats';
  
  static const String energyTotal = '/energy/total';
  static const String energyHistory = '/energy/history';
  
  static const String waterTotal = '/water/total';
  static const String waterHistory = '/water/history';
  
  static const String gamificationProfile = '/gamification/profile';
  static const String achievements = '/gamification/achievements';
  static const String leaderboard = '/gamification/leaderboard';
  
  // Timeout
  static const Duration timeout = Duration(seconds: 10);
}