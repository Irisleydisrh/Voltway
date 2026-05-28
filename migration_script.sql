-- =============================================
-- Migration Script: Update to Professional Schema
-- Run this after backing up your existing database
-- =============================================

-- Step 1: Backup existing data (if any)
-- CREATE TABLE backup_users AS SELECT * FROM users;
-- CREATE TABLE backup_stations AS SELECT * FROM stations;
-- CREATE TABLE backup_vehicles AS SELECT * FROM vehicles;
-- CREATE TABLE backup_reservations AS SELECT * FROM reservations;
-- CREATE TABLE backup_charging_sessions AS SELECT * FROM charging_sessions;

-- Step 2: Drop existing tables (in correct order due to foreign keys)
-- DROP TABLE IF EXISTS charging_sessions CASCADE;
-- DROP TABLE IF EXISTS reservations CASCADE;
-- DROP TABLE IF EXISTS vehicles CASCADE;
-- DROP TABLE IF EXISTS stations CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS payment_logs CASCADE;

-- Step 3: Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- Step 4: Run the new schema from database_schema.sql

-- Step 5: Migrate data (uncomment and modify as needed based on your existing data)
-- Note: This is a template - adjust based on your actual data structure

/*
-- Migrate users (if you had existing users)
INSERT INTO users (id, email, name, phone, password_hash, created_at, updated_at)
SELECT
    uuid_generate_v4(),
    email,
    name,
    phone,
    'temp_hash_' || id, -- You'll need to properly hash passwords
    created_at,
    updated_at
FROM backup_users;

-- Migrate stations (convert old location format to PostGIS)
INSERT INTO stations (
    id, osm_id, source, name, location, address, total_spots,
    available_spots, status, created_at, updated_at
)
SELECT
    uuid_generate_v4(),
    NULL, -- No OSM ID for existing data
    'manual',
    name,
    ST_MakePoint(longitude, latitude)::geography, -- Convert old lat/lng to PostGIS
    address,
    total_spots,
    available_spots,
    CASE WHEN is_available THEN 'available' ELSE 'maintenance' END,
    created_at,
    updated_at
FROM backup_stations;

-- Add default chargers and connectors for existing stations
INSERT INTO chargers (id, station_id, charger_number, max_power_kw, status)
SELECT
    uuid_generate_v4(),
    s.id,
    'CH-001',
    22.0,
    'available'
FROM stations s;

INSERT INTO charger_connectors (id, charger_id, connector_type_id, max_power_kw, status)
SELECT
    uuid_generate_v4(),
    c.id,
    (SELECT id FROM connector_types WHERE name = 'Type 2'),
    22.0,
    'available'
FROM chargers c;

-- Migrate vehicles
INSERT INTO vehicles (
    id, user_id, brand, model, year, license_plate,
    battery_capacity, connector_type_id, created_at, updated_at
)
SELECT
    uuid_generate_v4(),
    u.id,
    make,
    model,
    year,
    license_plate,
    battery_capacity,
    (SELECT id FROM connector_types WHERE name = 'Type 2'), -- Default connector
    v.created_at,
    v.updated_at
FROM backup_vehicles v
JOIN users u ON v.user_id::text = u.id::text; -- Adjust join condition as needed

-- Migrate reservations
INSERT INTO reservations (
    id, user_id, station_id, station_name, charger_connector_id,
    start_time, end_time, duration, status, notes, estimated_cost,
    created_at, updated_at
)
SELECT
    uuid_generate_v4(),
    u.id,
    s.id,
    r.station_name,
    (SELECT cc.id FROM charger_connectors cc
     JOIN chargers c ON cc.charger_id = c.id
     WHERE c.station_id = s.id LIMIT 1), -- Get first available connector
    r.start_time,
    r.end_time,
    r.duration,
    r.status,
    r.notes,
    r.estimated_cost,
    r.created_at,
    r.updated_at
FROM backup_reservations r
JOIN users u ON r.user_id::text = u.id::text
JOIN stations s ON r.station_id::text = s.id::text;

-- Migrate charging sessions
INSERT INTO charging_sessions (
    id, user_id, station_id, charger_connector_id, start_time,
    end_time, duration, energy_delivered, cost, status,
    created_at, updated_at
)
SELECT
    uuid_generate_v4(),
    u.id,
    s.id,
    (SELECT cc.id FROM charger_connectors cc
     JOIN chargers c ON cc.charger_id = c.id
     WHERE c.station_id = s.id LIMIT 1),
    cs.start_time,
    cs.end_time,
    cs.duration,
    cs.energy_delivered,
    cs.cost,
    cs.status,
    cs.created_at,
    cs.updated_at
FROM backup_charging_sessions cs
JOIN users u ON cs.user_id::text = u.id::text
JOIN stations s ON cs.station_id::text = s.id::text;

*/

-- Step 6: Insert default data
INSERT INTO roles (name, description) VALUES
('user', 'Regular user'),
('operator', 'Station operator'),
('admin', 'System administrator')
ON CONFLICT (name) DO NOTHING;

INSERT INTO connector_types (name, power_type, max_power_kw, description) VALUES
('Type 2', 'AC', 22.0, 'IEC 62196 Type 2 (Mennekes)'),
('CCS', 'DC', 150.0, 'Combined Charging System'),
('CHAdeMO', 'DC', 100.0, 'CHAdeMO protocol'),
('Tesla SC', 'DC', 150.0, 'Tesla Supercharger'),
('Tesla DC', 'DC', 250.0, 'Tesla Destination Charger')
ON CONFLICT (name) DO NOTHING;

INSERT INTO operators (name, website) VALUES
('Tesla', 'https://www.tesla.com'),
('Ionity', 'https://www.ionity.eu'),
('EVgo', 'https://www.evgo.com'),
('ChargePoint', 'https://www.chargepoint.com')
ON CONFLICT (name) DO NOTHING;

-- Step 7: Create default admin user (change password after creation)
/*
INSERT INTO users (email, password_hash, name, is_active, email_verified) VALUES
('admin@voltway.com', '$2b$10$example.hash.here', 'Administrator', true, true);

INSERT INTO user_roles (user_id, role_id) VALUES
((SELECT id FROM users WHERE email = 'admin@voltway.com'), (SELECT id FROM roles WHERE name = 'admin'));
*/

-- Step 8: Verify migration
-- Run these queries to check if everything migrated correctly:
/*
SELECT 'Users' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'Stations', COUNT(*) FROM stations
UNION ALL
SELECT 'Chargers', COUNT(*) FROM chargers
UNION ALL
SELECT 'Charger Connectors', COUNT(*) FROM charger_connectors
UNION ALL
SELECT 'Vehicles', COUNT(*) FROM vehicles
UNION ALL
SELECT 'Reservations', COUNT(*) FROM reservations
UNION ALL
SELECT 'Charging Sessions', COUNT(*) FROM charging_sessions;
*/