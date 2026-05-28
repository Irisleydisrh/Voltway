# Voltway - Professional Electric Vehicle Charging App

## 🚗 Descripción

Voltway es una aplicación Flutter profesional para la gestión de estaciones de carga de vehículos eléctricos. Diseñada siguiendo las mejores prácticas de la industria, incluye un esquema de base de datos avanzado con PostGIS para geolocalización, arquitectura modular, y funcionalidades completas de gestión de carga eléctrica.

## 🏆 Características Principales

- **Búsqueda Inteligente**: Encuentra estaciones cercanas usando PostGIS
- **Sistema de Reservas**: Reserva conectores específicos en tiempo real
- **Gestión de Sesiones**: Monitoreo completo de sesiones de carga
- **Sistema de Pagos**: Integración múltiple (Stripe, PayPal, ENZONA)
- **Reviews y Ratings**: Sistema de reseñas de usuarios
- **Notificaciones**: Sistema completo de notificaciones push
- **Analytics**: Estadísticas detalladas de uso y rendimiento
- **Multi-tenancy**: Soporte para múltiples operadores
- **OpenStreetMap**: Integración nativa con datos geoespaciales

## 🛠️ Tecnologías Utilizadas

### Frontend

- **Framework**: Flutter 3.x
- **Lenguaje**: Dart
- **UI**: Material Design 3
- **Mapas**: FlutterMap + OpenStreetMap
- **Estado**: BLoC Pattern
- **Inyección**: GetIt

### Backend & Base de Datos

- **Base de Datos**: PostgreSQL 15+ con PostGIS 3.x
- **Geolocalización**: PostGIS (GEOGRAPHY types)
- **Autenticación**: bcrypt + JWT
- **Pagos**: Integración múltiple
- **APIs**: RESTful con Node.js/Express (planeado)

### DevOps & Tools

- **Container**: Docker & Docker Compose
- **CI/CD**: GitHub Actions (planeado)
- **Testing**: Flutter Test + Integration Tests
- **Linting**: Flutter Analyze + Custom Rules

## 📋 Prerrequisitos

- **Flutter SDK**: 3.16.0 o superior
- **Dart SDK**: 3.2.0 o superior
- **PostgreSQL**: 15.0 o superior con PostGIS 3.3+
- **Docker**: 24.0+ (opcional pero recomendado)
- **Git**: 2.30+

## 🚀 Instalación y Configuración

### 1. Clonar el Repositorio

```bash
git clone <repository-url>
cd voltway
```

### 2. Instalar Dependencias de Flutter

```bash
flutter pub get
flutter doctor
```

### 3. Configurar PostgreSQL con PostGIS

#### Opción A: Docker (Recomendado)

```bash
# Crear red Docker
docker network create voltway-network

# Ejecutar PostgreSQL con PostGIS
docker run --name voltway-postgres \
  --network voltway-network \
  -e POSTGRES_DB=Voltway_db \
  -e POSTGRES_USER=voltway_app \
  -e POSTGRES_PASSWORD=admin123 \
  -p 5432:5432 \
  -v voltway_data:/var/lib/postgresql/data \
  -d postgis/postgis:15-3.3

# Verificar conexión
docker exec -it voltway-postgres psql -U voltway_app -d Voltway_db
```

#### Opción B: Instalación Local

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install postgresql-15-postgis-3

# macOS con Homebrew
brew install postgresql@15
brew install postgis

# Crear base de datos
createdb Voltway_db
psql Voltway_db -c "CREATE EXTENSION postgis;"
```

### 4. Configurar Variables de Entorno

Crear archivo `.env` en la raíz del proyecto:

```env
# Base de Datos
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=Voltway_db
DATABASE_USER=voltway_app
DATABASE_PASSWORD=admin123

# JWT
JWT_SECRET=your-super-secret-jwt-key-here
JWT_EXPIRE=24h

# Pagos
STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...
PAYPAL_CLIENT_ID=...
PAYPAL_CLIENT_SECRET=...

# ENZONA (Cuba)
ENZONA_API_KEY=...
ENZONA_API_SECRET=...

# OpenStreetMap
OSM_API_BASE_URL=https://overpass-api.de/api/interpreter

# App Config
APP_ENV=development
LOG_LEVEL=debug
```

### 5. Ejecutar Migraciones de Base de Datos

```bash
# Conectar a PostgreSQL
psql -U voltway_app -d Voltway_db -f database_schema.sql

# Si tienes datos existentes, ejecutar migración
psql -U voltway_app -d Voltway_db -f migration_script.sql
```

### 6. Crear Usuario Administrador

```sql
-- Ejecutar en PostgreSQL
INSERT INTO users (email, password_hash, name, is_active, email_verified)
VALUES ('admin@voltway.com', '$2b$10$example.hash.here', 'Administrator', true, true);

INSERT INTO user_roles (user_id, role_id)
SELECT u.id, r.id FROM users u, roles r
WHERE u.email = 'admin@voltway.com' AND r.name = 'admin';
```

### 7. Ejecutar la Aplicación

```bash
# Desarrollo
flutter run

# Construir para producción
flutter build apk --release
flutter build ios --release
```

## 🗄️ Arquitectura de Base de Datos

### Esquema Profesional

El esquema incluye 18+ tablas organizadas en módulos:

#### 👥 Módulo de Usuarios

- `users`: Perfiles de usuario con autenticación
- `roles`: Sistema de roles (user, operator, admin)
- `user_roles`: Relación muchos-a-muchos

#### 🚗 Módulo de Vehículos

- `vehicles`: Información de vehículos eléctricos
- `connector_types`: Tipos de conectores (CCS, CHAdeMO, etc.)

#### 🔌 Módulo de Estaciones

- `stations`: Estaciones de carga con PostGIS
- `operators`: Operadores de estaciones (Tesla, Ionity, etc.)
- `chargers`: Cargadores individuales
- `charger_connectors`: Conectores específicos

#### 📅 Módulo de Reservas y Sesiones

- `reservations`: Sistema de reservas
- `charging_sessions`: Sesiones de carga activas/completadas

#### 💳 Módulo de Pagos

- `payments`: Transacciones de pago
- `payment_methods`: Métodos de pago guardados
- `payment_logs`: Logs de depuración

#### ⭐ Módulo Social

- `reviews`: Reseñas de estaciones
- `favorites`: Estaciones favoritas
- `notifications`: Sistema de notificaciones

#### 📊 Módulo Analytics

- `station_stats`: Estadísticas de rendimiento
- `user_search_history`: Historial de búsquedas

### Características Geoespaciales

```sql
-- Búsqueda de estaciones cercanas
SELECT *
FROM stations
WHERE ST_DWithin(
  location,
  ST_MakePoint(-82.3666, 23.1136)::geography,
  5000  -- 5km radius
);

-- Índices geoespaciales
CREATE INDEX idx_stations_location ON stations USING GIST (location);
```

## 🔧 Scripts y Utilidades

### Generar Datos de Prueba

```bash
# Ejecutar script de datos de ejemplo
psql -U voltway_app -d Voltway_db -c "
INSERT INTO stations (name, location, total_spots, available_spots, status)
SELECT
  'Station ' || i,
  ST_MakePoint(-82.3666 + random(), 23.1136 + random())::geography,
  4, 3, 'available'
FROM generate_series(1, 100) i;
"
```

### Backup y Restore

```bash
# Backup
pg_dump -U voltway_app Voltway_db > backup_$(date +%Y%m%d).sql

# Restore
psql -U voltway_app Voltway_db < backup_20241201.sql
```

## 🧪 Testing

```bash
# Ejecutar tests unitarios
flutter test

# Ejecutar tests de integración
flutter test integration_test/

# Análisis de código
flutter analyze

# Formatear código
dart format .
```

## 📱 Características de la App

### Para Usuarios

- **Registro/Login**: Autenticación segura
- **Búsqueda de Estaciones**: Mapa interactivo con filtros
- **Reservas**: Reserva de conectores en tiempo real
- **Sesiones de Carga**: Monitoreo en vivo
- **Pagos**: Múltiples métodos de pago
- **Perfil**: Gestión de vehículos y métodos de pago
- **Favoritos**: Guardar estaciones preferidas
- **Reviews**: Calificar y reseñar estaciones

### Para Operadores

- **Gestión de Estaciones**: CRUD completo
- **Monitoreo**: Estado en tiempo real
- **Analytics**: Reportes de uso y ingresos
- **Mantenimiento**: Gestión de conectores

### Para Administradores

- **Panel de Control**: Vista general del sistema
- **Gestión de Usuarios**: Moderación y soporte
- **Reportes**: Analytics avanzados
- **Configuración**: Ajustes del sistema

## 🔌 Integraciones

### OpenStreetMap

- **Overpass API**: Consulta de datos de estaciones
- **Caching**: Almacenamiento local de datos geo
- **Sincronización**: Actualización automática

### Pagos

- **Stripe**: Pagos internacionales
- **PayPal**: Wallet digital
- **ENZONA**: Pagos locales en Cuba
- **Transfermóvil**: Billetera móvil cubana

### Mapas y Navegación

- **FlutterMap**: Renderizado de mapas
- **OpenStreetMap**: Datos cartográficos libres
- **Geolocalización**: GPS nativo

## 🚀 Roadmap

### Fase 1 (Actual) ✅

- Esquema de BD profesional
- Autenticación básica
- Búsqueda de estaciones
- Sistema de reservas

### Fase 2 (Próximo mes)

- Backend Node.js/Express
- APIs RESTful completas
- Notificaciones push
- App móvil nativa

### Fase 3 (3 meses)

- Analytics avanzados
- Integración IoT
- App para operadores
- Marketplace de energía

## 🤝 Contribuir

1. Fork el proyecto
2. Crear rama feature (`git checkout -b feature/AmazingFeature`)
3. Commit cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

## 📝 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para más detalles.

## 📞 Contacto

- **Email**: info@voltway.com
- **Website**: https://voltway.com
- **Issues**: [GitHub Issues](https://github.com/your-repo/issues)

## 🙏 Agradecimientos

- Comunidad Flutter por el framework increíble
- OpenStreetMap por los datos geoespaciales
- PostgreSQL/PostGIS por la base de datos robusta
- Comunidad de desarrollo cubano

---

**Voltway** - Carga eléctrica inteligente para Cuba 🇨🇺⚡
-d postgres:13

# Ejecutar el script de base de datos

docker exec -i voltway-db psql -U postgres -d Voltway_db < database_schema.sql

````

#### Opción B: Instalación Local de PostgreSQL

```bash
# Crear la base de datos
createdb Voltway_db

# Configurar el usuario y contraseña
psql -c "CREATE USER postgres WITH PASSWORD 'admin123';"
psql -c "GRANT ALL PRIVILEGES ON DATABASE Voltway_db TO postgres;"

# Ejecutar el script de esquema
psql -U postgres -d Voltway_db -f database_schema.sql
````

### 4. Configurar Variables de Entorno

Crear un archivo `.env` en la raíz del proyecto:

```env
# Base de datos
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=Voltway_db
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=admin123

# API Keys (para producción)
ENZONA_API_KEY=your_api_key
ENZONA_SECRET=your_secret
TRANSFERMOVIL_API_KEY=your_api_key
TRANSFERMOVIL_SECRET=your_secret

# Configuración de la app
APP_ENV=development
ENABLE_LOGS=true
```

### 5. Ejecutar la aplicación

```bash
flutter run
```

## 📊 Estructura de la Base de Datos

La aplicación utiliza las siguientes tablas principales:

- **`users`**: Información de usuarios
- **`stations`**: Estaciones de carga
- **`vehicles`**: Vehículos de los usuarios
- **`reservations`**: Reservas de carga
- **`charging_sessions`**: Sesiones de carga activas/completadas
- **`payment_logs`**: Logs de transacciones de pago
- **`notifications`**: Notificaciones del sistema

### Datos de Prueba

El script incluye datos de prueba para 3 estaciones en La Habana:

1. **Estación Central La Habana** - Calle 23, Vedado
2. **Centro Comercial Galería Paseo** - Ave. 3ra, Miramar
3. **Hotel Nacional** - Calle O, Vedado

## 🔧 Características Principales

### 👤 Gestión de Usuarios

- Registro y autenticación
- Perfiles de usuario
- Gestión de vehículos

### 🔌 Estaciones de Carga

- Mapa interactivo con estaciones
- Información en tiempo real de disponibilidad
- Detalles de conectores y precios

### 📅 Reservas

- Sistema de reservas por horario
- Verificación de disponibilidad
- Gestión de reservas activas

### ⚡ Sesiones de Carga

- Monitoreo en tiempo real
- Simulación de carga
- Historial de sesiones

### 💳 Pagos

- Integración con ENZONA
- Integración con Transfermóvil
- Generación de recibos PDF

## 🏗️ Arquitectura

La aplicación sigue los principios de Clean Architecture:

```
lib/
├── core/           # Utilidades y configuración
├── domain/         # Entidades y lógica de negocio
├── data/           # Capa de datos (repositories, datasources)
├── presentation/   # UI (views, viewmodels, widgets)
└── injection_container.dart  # Inyección de dependencias
```

## 🧪 Testing

```bash
# Ejecutar tests
flutter test

# Ejecutar tests con cobertura
flutter test --coverage
```

## 📦 Build para Producción

### Android

```bash
flutter build apk --release
# o
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## 🔒 Seguridad

- **Contraseñas**: Hash con bcrypt
- **Conexión BD**: SSL cuando está en producción
- **Validación**: Input sanitization
- **Logs**: Sistema de logging estructurado

## 🤝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📝 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 📞 Soporte

Para soporte técnico, por favor contacta al equipo de desarrollo o crea un issue en el repositorio.

---

**Desarrollado con ❤️ para la comunidad de vehículos eléctricos en Cuba**
