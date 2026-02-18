import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../models/device.dart';
import '../../services/device_service.dart';
import '../../services/energy_service.dart';
import '../../services/water_service.dart';
import '../auth/login_screen.dart';
import '../devices/device_detail_screen.dart';
import '../gamification/gamification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<Device> _devices = [];
  Map<String, dynamic>? _energyData;
  Map<String, dynamic>? _waterData;
  Timer? _refreshTimer;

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

    final devices = await DeviceService.getDevices();
    final energy = await EnergyService.getTotal();
    final water = await WaterService.getTotal();

    setState(() {
      _devices = devices;
      _energyData = energy;
      _waterData = water;
      _isLoading = false;
    });
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WattBeaber'),
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events),
            tooltip: 'Gamificación',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GamificationScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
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
                    // Saludo
                    Text(
                      '¡Hola, ${user?.name ?? "Usuario"}!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Resumen de consumo',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),

                    // Tarjetas de consumo
                    Row(
                      children: [
                        Expanded(
                          child: _buildConsumptionCard(
                            title: 'Energía',
                            value: _toDouble(_energyData?['totalPower']).toStringAsFixed(1),
                            unit: 'W',
                            icon: Icons.bolt,
                            color: AppColors.energyMedium,
                            subtitle: '${_toDouble(_energyData?['totalEnergy']).toStringAsFixed(2)} kWh',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildConsumptionCard(
                            title: 'Agua',
                            value: _toDouble(_waterData?['totalFlow']).toStringAsFixed(1),
                            unit: 'L/min',
                            icon: Icons.water_drop,
                            color: AppColors.waterFlow,
                            subtitle: '${_toDouble(_waterData?['totalVolume']).toStringAsFixed(1)} L total',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Título dispositivos
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mis Dispositivos',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        TextButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Función próximamente')),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Lista de dispositivos
                    if (_devices.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text('No tienes dispositivos vinculados'),
                        ),
                      )
                    else
                      ..._devices.map((device) => _buildDeviceCard(device)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildConsumptionCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceCard(Device device) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: device.isEnergy
              ? AppColors.energyMedium.withAlpha(51)
              : AppColors.waterFlow.withAlpha(51),
          child: Icon(
            device.isEnergy ? Icons.bolt : Icons.water_drop,
            color: device.isEnergy ? AppColors.energyMedium : AppColors.waterFlow,
          ),
        ),
        title: Text(device.deviceName),
        subtitle: Text(device.location ?? 'Sin ubicación'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: device.isActive ? Colors.green.withAlpha(51) : Colors.grey.withAlpha(51),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            device.isActive ? 'Activo' : 'Inactivo',
            style: TextStyle(
              fontSize: 12,
              color: device.isActive ? Colors.green : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DeviceDetailScreen(device: device),
            ),
          );
        },
      ),
    );
  }
}