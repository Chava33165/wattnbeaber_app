# WattBeaber

Aplicacion movil para monitoreo en tiempo real de consumo energetico e hidrico con sistema de gamificacion integrado.

## v0.1.0 - Primera Version

Esta es la primera version funcional de WattBeaber. Incluye la estructura base del proyecto y las pantallas principales con integracion al backend.

### Que incluye

**Autenticacion**
- Login y registro de usuarios
- Manejo de sesion con JWT
- Almacenamiento local del token

**Dashboard**
- Tarjetas de consumo de energia y agua en tiempo real
- Lista de dispositivos conectados
- Auto-refresh cada 30 segundos

**Dispositivos IoT**
- Listado de dispositivos registrados
- Vista de detalle con estadisticas
- Graficas de consumo por periodo (24h, 7 dias, 30 dias)

**Gamificacion**
- Perfil con nivel, puntos y racha
- Sistema de logros
- Tabla de posiciones (leaderboard)

**Graficas**
- Graficas de linea con fl_chart
- Tooltips interactivos
- Gradientes y ejes dinamicos

## Stack Tecnologico

| Tecnologia | Uso |
|------------|-----|
| Flutter 3.x | Framework |
| Dart | Lenguaje |
| Provider | State Management |
| http | Cliente HTTP |
| shared_preferences | Almacenamiento local |
| jwt_decoder | Decodificacion de tokens |
| fl_chart | Graficas |
| intl | Formateo de fechas |

## Estructura del Proyecto

```
lib/
├── config/          # Colores, tema, configuracion API
├── models/          # Modelos de datos (User, Device, Reading, etc.)
├── services/        # Servicios de API (auth, devices, energy, water, gamification)
├── providers/       # State management con Provider
├── screens/         # Pantallas (auth, home, devices, gamification)
└── widgets/         # Widgets reutilizables (stat_card, consumption_chart)
```

## Requisitos

- Flutter SDK >= 3.9.2
- Dart SDK >= 3.9.2
- Conexion al servidor backend (API REST)

## Instalacion

```bash
# Clonar el repositorio
git clone https://github.com/Chava33165/wattnbeaber_app.git
cd wattnbeaber_app

# Instalar dependencias
flutter pub get

# Ejecutar la app
flutter run
```

## Estado Actual

Esta version es funcional pero tiene areas de mejora identificadas:

- [ ] Rediseno visual con estilo Apple Health/Fitness
- [ ] Mejora de integracion con backend (manejo de errores, refresh token)
- [ ] Integracion MQTT para datos en tiempo real
- [ ] Filtrado de datos por dispositivo en vista de detalle
- [ ] Splash screen y auto-login
- [ ] Modo oscuro

## Autor

Desarrollado por **Chava33165**
