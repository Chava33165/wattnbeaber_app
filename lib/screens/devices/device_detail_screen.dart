import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/device.dart';
import '../../models/reading.dart';
import '../../services/energy_service.dart';
import '../../services/water_service.dart';
import '../../widgets/consumption_chart.dart';
import '../../widgets/stat_card.dart';

class DeviceDetailScreen extends StatefulWidget {
  final Device device;

  const DeviceDetailScreen({
    super.key,
    required this.device,
  });

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  bool _isLoading = true;
  String _selectedPeriod = 'day';
  List<Reading> _readings = [];
  Map<String, dynamic>? _stats;
  Timer? _refreshTimer;
  DateTime? _lastUpdate;

  final List<Map<String, String>> _periods = [
    {'value': 'day', 'label': '24h'},
    {'value': 'week', 'label': '7d'},
    {'value': 'month', 'label': '30d'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _loadData();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      if (widget.device.isEnergy) {
        final history = await EnergyService.getHistory(_selectedPeriod);
        final total = await EnergyService.getTotal();
        
        setState(() {
          _readings = history.map((json) => Reading.fromEnergyJson(json)).toList();
          _stats = total;
        });
      } else {
        final history = await WaterService.getHistory(_selectedPeriod);
        final total = await WaterService.getTotal();
        
        setState(() {
          _readings = history.map((json) => Reading.fromWaterJson(json)).toList();
          _stats = total;
        });
      }
    } catch (e) {
      print('Error loading device data: $e');
    }

    setState(() {
      _isLoading = false;
      _lastUpdate = DateTime.now();
    });
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _getTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    return '${diff.inHours}h';
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.device.isEnergy 
        ? AppColors.energyMedium 
        : AppColors.waterFlow;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.device.deviceName),
            if (_lastUpdate != null)
              Text(
                'Actualizado hace ${_getTimeAgo(_lastUpdate!)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header del dispositivo
                    _buildDeviceHeader(color),
                    const SizedBox(height: 24),

                    // Estadísticas actuales
                    Text(
                      'Estado Actual',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _buildStatsGrid(color),
                    const SizedBox(height: 24),

                    // Selector de período
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Historial de Consumo',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SegmentedButton<String>(
                              segments: _periods.map((period) {
                                return ButtonSegment<String>(
                                  value: period['value']!,
                                  label: Text(period['label']!),
                                );
                              }).toList(),
                              selected: {_selectedPeriod},
                              onSelectionChanged: (Set<String> selected) {
                                setState(() {
                                  _selectedPeriod = selected.first;
                                });
                                _loadData();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Gráfica
                    Card(
                      child: ConsumptionChart(
                        readings: _readings,
                        color: color,
                        period: _selectedPeriod,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Información adicional
                    _buildAdditionalInfo(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDeviceHeader(Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                widget.device.isEnergy ? Icons.bolt : Icons.water_drop,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.device.deviceName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.device.location ?? 'Sin ubicación',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.device.isActive 
                    ? Colors.green.withOpacity(0.1) 
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: widget.device.isActive ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.device.isActive ? 'Activo' : 'Inactivo',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: widget.device.isActive ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(Color color) {
    if (_stats == null) {
      return const Center(child: Text('No hay estadísticas disponibles'));
    }

    if (widget.device.isEnergy) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.8,
        children: [
          StatCard(
            label: 'Potencia Actual',
            value: '${_toDouble(_stats!['totalPower']).toStringAsFixed(1)} W',
            icon: Icons.flash_on,
            color: color,
          ),
          StatCard(
            label: 'Energía Total',
            value: '${_toDouble(_stats!['totalEnergy']).toStringAsFixed(2)} kWh',
            icon: Icons.battery_charging_full,
            color: color,
          ),
        ],
      );
    } else {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.8,
        children: [
          StatCard(
            label: 'Flujo Actual',
            value: '${_toDouble(_stats!['totalFlow']).toStringAsFixed(1)} L/min',
            icon: Icons.water,
            color: color,
          ),
          StatCard(
            label: 'Volumen Total',
            value: '${_toDouble(_stats!['totalVolume']).toStringAsFixed(1)} L',
            icon: Icons.water_drop,
            color: color,
          ),
        ],
      );
    }
  }

  Widget _buildAdditionalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Dispositivo',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildInfoRow('ID', widget.device.deviceId),
            const Divider(height: 24),
            _buildInfoRow('Tipo', widget.device.isEnergy ? 'Energía' : 'Agua'),
            const Divider(height: 24),
            _buildInfoRow('Estado', widget.device.isActive ? 'Activo' : 'Inactivo'),
            const Divider(height: 24),
            _buildInfoRow('Ubicación', widget.device.location ?? 'No especificada'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}