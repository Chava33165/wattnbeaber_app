import 'dart:convert';
import '../config/api_config.dart';
import 'api_service.dart';

class WaterService {
  static Future<Map<String, dynamic>?> getTotal() async {
    try {
      final response = await ApiService.get(ApiConfig.waterTotal);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      }
      return null;
    } catch (e) {
      print('Error getting water total: $e');
      return null;
    }
  }

  static Future<List<dynamic>> getHistory(String period) async {
    try {
      final response = await ApiService.get('${ApiConfig.waterHistory}?period=$period');
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        // ✅ CORRECCIÓN: El backend devuelve data.data (doble anidado)
        if (data['data'] != null && data['data']['data'] != null) {
          return data['data']['data'];
        }
        return [];
      }
      return [];
    } catch (e) {
      print('Error getting water history: $e');
      return [];
    }
  }
}