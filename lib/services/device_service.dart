import 'dart:convert';
import '../config/api_config.dart';
import '../models/device.dart';
import 'api_service.dart';

class DeviceService {
  static Future<List<Device>> getDevices() async {
    try {
      final response = await ApiService.get(ApiConfig.devices);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        // El backend devuelve { data: { devices: [...] } }
        final devicesData = data['data'];
        
        // Verificar si 'devices' es una lista o si data ya es la lista
        if (devicesData is Map && devicesData.containsKey('devices')) {
          return (devicesData['devices'] as List)
              .map((device) => Device.fromJson(device))
              .toList();
        } else if (devicesData is List) {
          return devicesData
              .map((device) => Device.fromJson(device))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('Error getting devices: $e');
      return [];
    }
  }
}