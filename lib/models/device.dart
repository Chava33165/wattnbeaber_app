class Device {
  final String id;
  final String userId;
  final String deviceId;
  final String deviceName;
  final String deviceType; // 'energy' o 'water'
  final String? location;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Device({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    this.location,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'],
      userId: json['user_id'],
      deviceId: json['device_id'],
      deviceName: json['device_name'],
      deviceType: json['device_type'],
      location: json['location'],
      status: json['status'] ?? 'active',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  bool get isEnergy => deviceType == 'energy';
  bool get isWater => deviceType == 'water';
  bool get isActive => status == 'active';
}