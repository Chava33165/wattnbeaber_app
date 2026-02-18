import 'dart:convert';
import '../config/api_config.dart';
import 'api_service.dart';

class EnergyService {
  static Future<Map<String, dynamic>?> getTotal() async {
    try {
      final response = await ApiService.get(ApiConfig.energyTotal);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      }
      return null;
    } catch (e) {
      print('Error getting energy total: $e');
      return null;
    }
  }

  static Future<List<dynamic>> getHistory(String period) async {
    try {
      final response = await ApiService.get('${ApiConfig.energyHistory}?period=$period');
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
      print('Error getting energy history: $e');
      return [];
    }
  }
}