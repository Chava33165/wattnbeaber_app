class Reading {
  final DateTime timestamp;
  final double value;
  final String unit;

  Reading({
    required this.timestamp,
    required this.value,
    required this.unit,
  });

  // Factory para energía desde API
  factory Reading.fromEnergyJson(Map<String, dynamic> json) {
    return Reading(
      timestamp: DateTime.parse(json['hour']),
      value: _toDouble(json['avg_power']),
      unit: 'W',
    );
  }

  // Factory para agua desde API
  factory Reading.fromWaterJson(Map<String, dynamic> json) {
    return Reading(
      timestamp: DateTime.parse(json['hour']),
      value: _toDouble(json['avg_flow']),
      unit: 'L/min',
    );
  }

  // Helper para convertir valores a double
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}