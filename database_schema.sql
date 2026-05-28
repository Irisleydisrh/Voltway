-- =============================================
-- Voltway Database Schema - Professional Version
-- PostgreSQL Database: Voltway_db with PostGIS
-- =============================================

-- Enable PostGIS extension (required for geospatial features)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- =============================================
-- 1. Users Module
-- =============================================

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    name VARCHAR(255),
    phone VARCHAR(50),
    avatar_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Roles table
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, -- admin, user, operator
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User roles junction table
CREATE TABLE IF NOT EXISTS user_roles (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id INTEGER REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id)
);

-- =============================================
-- 2. Vehicles Module
-- =============================================

-- Connector types table
CREATE TABLE IF NOT EXISTS connector_types (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, -- CCS, CHAdeMO, Type2, Tesla, etc.
    power_type VARCHAR(50), -- AC, DC
    max_power_kw DECIMAL(6,2),
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Vehicles table
CREATE TABLE IF NOT EXISTS vehicles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    brand VARCHAR(100),
    model VARCHAR(100),
    year INTEGER,
    license_plate VARCHAR(20),
    battery_capacity DECIMAL(6,2), -- in kWh
    connector_type_id INTEGER REFERENCES connector_types(id),
    color VARCHAR(50),
    nickname VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_year CHECK (year >= 1900 AND year <= EXTRACT(YEAR FROM CURRENT_DATE) + 1),
    CONSTRAINT valid_battery CHECK (battery_capacity > 0)
);

-- =============================================
-- 3. Stations Module
-- =============================================

-- Operators table
CREATE TABLE IF NOT EXISTS operators (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL, -- Tesla, Ionity, EVgo, etc.
    website TEXT,
    contact_email VARCHAR(255),
    contact_phone VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Stations table with PostGIS
CREATE TABLE IF NOT EXISTS stations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    osm_id BIGINT UNIQUE, -- OpenStreetMap ID for external data
    source VARCHAR(50) DEFAULT 'manual', -- osm, manual, api
    name VARCHAR(255) NOT NULL,
    location GEOGRAPHY(POINT, 4326) NOT NULL, -- PostGIS geography type
    address TEXT,
    operator_id INTEGER REFERENCES operators(id),
    total_spots INTEGER NOT NULL DEFAULT 0,
    available_spots INTEGER NOT NULL DEFAULT 0,
    estimated_wait_time INTEGER NOT NULL DEFAULT 0, -- in minutes
    status VARCHAR(50) NOT NULL DEFAULT 'available', -- available, partially_occupied, full, maintenance, offline
    description TEXT,
    operating_hours JSONB, -- Store operating hours as JSON
    pricing JSONB, -- Store pricing information as JSON
    amenities TEXT[], -- Array of amenities
    is_active BOOLEAN DEFAULT TRUE,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_spots CHECK (available_spots >= 0 AND available_spots <= total_spots),
    CONSTRAINT valid_status CHECK (status IN ('available', 'partially_occupied', 'full', 'maintenance', 'offline'))
);

-- Chargers table (chargers within stations)
CREATE TABLE IF NOT EXISTS chargers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
    charger_number VARCHAR(50), -- Charger identifier within station
    max_power_kw DECIMAL(6,2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'available', -- available, occupied, maintenance, offline
    model VARCHAR(255),
    manufacturer VARCHAR(255),
    installation_date DATE,
    last_maintenance DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_charger_status CHECK (status IN ('available', 'occupied', 'maintenance', 'offline')),
    CONSTRAINT valid_power CHECK (max_power_kw > 0)
);

-- Charger connectors junction table
CREATE TABLE IF NOT EXISTS charger_connectors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    charger_id UUID NOT NULL REFERENCES chargers(id) ON DELETE CASCADE,
    connector_type_id INTEGER NOT NULL REFERENCES connector_types(id),
    max_power_kw DECIMAL(6,2),
    status VARCHAR(50) NOT NULL DEFAULT 'available', -- available, occupied, maintenance
    cable_attached BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_connector_status CHECK (status IN ('available', 'occupied', 'maintenance'))
);

-- =============================================
-- 4. Reservations Module
-- =============================================

CREATE TABLE IF NOT EXISTS reservations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    charger_connector_id UUID NOT NULL REFERENCES charger_connectors(id) ON DELETE CASCADE,
    station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
    station_name VARCHAR(255) NOT NULL,
    vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE NOT NULL,
    duration INTEGER NOT NULL, -- in minutes
    status VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, confirmed, active, completed, cancelled, no_show
    notes TEXT,
    estimated_cost DECIMAL(10,2),
    actual_cost DECIMAL(10,2),
    energy_delivered DECIMAL(8,2), -- in kWh
    cancellation_reason TEXT,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_duration CHECK (duration > 0),
    CONSTRAINT valid_times CHECK (end_time > start_time),
    CONSTRAINT valid_reservation_status CHECK (status IN ('pending', 'confirmed', 'active', 'completed', 'cancelled', 'no_show'))
);

-- =============================================
-- 5. Charging Sessions Module
-- =============================================

CREATE TABLE IF NOT EXISTS charging_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    reservation_id UUID REFERENCES reservations(id) ON DELETE SET NULL,
    charger_connector_id UUID NOT NULL REFERENCES charger_connectors(id) ON DELETE CASCADE,
    vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
    station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
    connector_type_id INTEGER REFERENCES connector_types(id),
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    duration INTEGER, -- in minutes
    energy_delivered DECIMAL(8,2), -- in kWh
    cost DECIMAL(10,2),
    status VARCHAR(50) NOT NULL DEFAULT 'active', -- active, completed, interrupted, failed
    power_curve JSONB, -- Store power delivery over time as JSON
    max_power DECIMAL(6,2), -- in kW
    average_power DECIMAL(6,2), -- in kW
    efficiency DECIMAL(5,2), -- percentage
    start_soc DECIMAL(5,2), -- State of charge at start (%)
    end_soc DECIMAL(5,2), -- State of charge at end (%)
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_session_status CHECK (status IN ('active', 'completed', 'interrupted', 'failed')),
    CONSTRAINT valid_soc CHECK (start_soc >= 0 AND start_soc <= 100 AND end_soc >= 0 AND end_soc <= 100)
);

-- =============================================
-- 6. Payments Module
-- =============================================

-- Payment methods table
CREATE TABLE IF NOT EXISTS payment_methods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    provider VARCHAR(50) NOT NULL, -- stripe, paypal, google_pay, apple_pay, enzona, transfermovil
    external_id VARCHAR(255), -- ID from payment provider
    last4 VARCHAR(10), -- Last 4 digits of card
    brand VARCHAR(50), -- visa, mastercard, etc.
    expiry_month INTEGER,
    expiry_year INTEGER,
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_provider CHECK (provider IN ('stripe', 'paypal', 'google_pay', 'apple_pay', 'enzona', 'transfermovil')),
    CONSTRAINT valid_expiry CHECK (expiry_month BETWEEN 1 AND 12 AND expiry_year >= EXTRACT(YEAR FROM CURRENT_DATE))
);

-- Payments table
CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_id UUID REFERENCES charging_sessions(id) ON DELETE SET NULL,
    reservation_id UUID REFERENCES reservations(id) ON DELETE SET NULL,
    payment_method_id UUID REFERENCES payment_methods(id) ON DELETE SET NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(10) NOT NULL DEFAULT 'CUP',
    status VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, processing, completed, failed, refunded
    payment_provider VARCHAR(50), -- stripe, paypal, enzona, transfermovil
    external_payment_id VARCHAR(255), -- ID from payment provider
    description TEXT,
    failure_reason TEXT,
    processed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT valid_payment_status CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'refunded')),
    CONSTRAINT valid_amount CHECK (amount >= 0)
);

-- =============================================
-- 7. Reviews and Favorites Module
-- =============================================

-- Favorites table
CREATE TABLE IF NOT EXISTS favorites (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    station_id UUID REFERENCES stations(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, station_id)
);

-- Reviews table
CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    is_verified BOOLEAN DEFAULT FALSE, -- Verified if user actually charged there
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 8. Notifications Module
-- =============================================

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL, -- info, warning, error, success, reservation_reminder, payment_success
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    related_entity_type VARCHAR(50), -- reservation, session, station, payment
    related_entity_id UUID,
    data JSONB, -- Additional data for the notification
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP WITH TIME ZONE
);

-- =============================================
-- 9. Analytics and Statistics Module
-- =============================================

-- Station statistics table
CREATE TABLE IF NOT EXISTS station_stats (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    station_id UUID NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    total_sessions INTEGER DEFAULT 0,
    total_energy DECIMAL(10,2) DEFAULT 0, -- in kWh
    total_revenue DECIMAL(10,2) DEFAULT 0,
    avg_session_duration DECIMAL(8,2), -- in minutes
    avg_wait_time DECIMAL(8,2), -- in minutes
    peak_hours JSONB, -- Store peak usage hours
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (station_id, date)
);

-- User search history (for recommendations)
CREATE TABLE IF NOT EXISTS user_search_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    search_location GEOGRAPHY(POINT, 4326),
    search_radius INTEGER, -- in meters
    searched_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 10. Payment Logs (for debugging)
-- =============================================

CREATE TABLE IF NOT EXISTS payment_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    level VARCHAR(20) NOT NULL, -- debug, info, warning, error
    message TEXT NOT NULL,
    payment_id UUID,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    status VARCHAR(50),
    error_message TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Indexes for Performance
-- =============================================

-- Users indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);

-- Roles indexes
CREATE INDEX IF NOT EXISTS idx_roles_name ON roles(name);

-- Vehicles indexes
CREATE INDEX IF NOT EXISTS idx_vehicles_user_id ON vehicles(user_id);
CREATE INDEX IF NOT EXISTS idx_vehicles_connector_type ON vehicles(connector_type_id);

-- Stations indexes (PostGIS spatial index)
CREATE INDEX IF NOT EXISTS idx_stations_location ON stations USING GIST (location);
CREATE INDEX IF NOT EXISTS idx_stations_status ON stations(status);
CREATE INDEX IF NOT EXISTS idx_stations_operator ON stations(operator_id);
CREATE INDEX IF NOT EXISTS idx_stations_osm_id ON stations(osm_id);
CREATE INDEX IF NOT EXISTS idx_stations_source ON stations(source);

-- Chargers indexes
CREATE INDEX IF NOT EXISTS idx_chargers_station_id ON chargers(station_id);
CREATE INDEX IF NOT EXISTS idx_chargers_status ON chargers(status);

-- Charger connectors indexes
CREATE INDEX IF NOT EXISTS idx_charger_connectors_charger_id ON charger_connectors(charger_id);
CREATE INDEX IF NOT EXISTS idx_charger_connectors_type ON charger_connectors(connector_type_id);
CREATE INDEX IF NOT EXISTS idx_charger_connectors_status ON charger_connectors(status);

-- Reservations indexes
CREATE INDEX IF NOT EXISTS idx_reservations_user_id ON reservations(user_id);
CREATE INDEX IF NOT EXISTS idx_reservations_station_id ON reservations(station_id);
CREATE INDEX IF NOT EXISTS idx_reservations_charger_connector ON reservations(charger_connector_id);
CREATE INDEX IF NOT EXISTS idx_reservations_status ON reservations(status);
CREATE INDEX IF NOT EXISTS idx_reservations_start_time ON reservations(start_time);
CREATE INDEX IF NOT EXISTS idx_reservations_time_range ON reservations(start_time, end_time);

-- Charging sessions indexes
CREATE INDEX IF NOT EXISTS idx_charging_sessions_user_id ON charging_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_charging_sessions_station_id ON charging_sessions(station_id);
CREATE INDEX IF NOT EXISTS idx_charging_sessions_charger_connector ON charging_sessions(charger_connector_id);
CREATE INDEX IF NOT EXISTS idx_charging_sessions_status ON charging_sessions(status);
CREATE INDEX IF NOT EXISTS idx_charging_sessions_start_time ON charging_sessions(start_time);

-- Payment methods indexes
CREATE INDEX IF NOT EXISTS idx_payment_methods_user_id ON payment_methods(user_id);
CREATE INDEX IF NOT EXISTS idx_payment_methods_provider ON payment_methods(provider);

-- Payments indexes
CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id);
CREATE INDEX IF NOT EXISTS idx_payments_session_id ON payments(session_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);
CREATE INDEX IF NOT EXISTS idx_payments_created_at ON payments(created_at);

-- Reviews indexes
CREATE INDEX IF NOT EXISTS idx_reviews_station_id ON reviews(station_id);
CREATE INDEX IF NOT EXISTS idx_reviews_user_id ON reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON reviews(rating);

-- Notifications indexes
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at);

-- Station stats indexes
CREATE INDEX IF NOT EXISTS idx_station_stats_station_id ON station_stats(station_id);
CREATE INDEX IF NOT EXISTS idx_station_stats_date ON station_stats(date);

-- User search history indexes
CREATE INDEX IF NOT EXISTS idx_user_search_history_user_id ON user_search_history(user_id);
CREATE INDEX IF NOT EXISTS idx_user_search_history_location ON user_search_history USING GIST (search_location);

-- Payment logs indexes
CREATE INDEX IF NOT EXISTS idx_payment_logs_level ON payment_logs(level);
CREATE INDEX IF NOT EXISTS idx_payment_logs_created_at ON payment_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_payment_logs_payment_id ON payment_logs(payment_id);

-- =============================================
-- Functions and Triggers
-- =============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_vehicles_updated_at BEFORE UPDATE ON vehicles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_stations_updated_at BEFORE UPDATE ON stations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_chargers_updated_at BEFORE UPDATE ON chargers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_charger_connectors_updated_at BEFORE UPDATE ON charger_connectors FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_reservations_updated_at BEFORE UPDATE ON reservations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_charging_sessions_updated_at BEFORE UPDATE ON charging_sessions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payment_methods_updated_at BEFORE UPDATE ON payment_methods FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON payments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_reviews_updated_at BEFORE UPDATE ON reviews FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_station_stats_updated_at BEFORE UPDATE ON station_stats FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to update station availability when reservation/charging status changes
CREATE OR REPLACE FUNCTION update_station_availability()
RETURNS TRIGGER AS $$
BEGIN
    -- Handle reservations
    IF TG_TABLE_NAME = 'reservations' THEN
        IF TG_OP = 'INSERT' AND NEW.status IN ('confirmed', 'active') THEN
            UPDATE stations SET available_spots = GREATEST(available_spots - 1, 0) WHERE id = NEW.station_id;
        ELSIF TG_OP = 'UPDATE' THEN
            IF OLD.status NOT IN ('confirmed', 'active') AND NEW.status IN ('confirmed', 'active') THEN
                UPDATE stations SET available_spots = GREATEST(available_spots - 1, 0) WHERE id = NEW.station_id;
            ELSIF OLD.status IN ('confirmed', 'active') AND NEW.status NOT IN ('confirmed', 'active') THEN
                UPDATE stations SET available_spots = LEAST(available_spots + 1, (SELECT total_spots FROM stations WHERE id = NEW.station_id)) WHERE id = NEW.station_id;
            END IF;
        ELSIF TG_OP = 'DELETE' AND OLD.status IN ('confirmed', 'active') THEN
            UPDATE stations SET available_spots = LEAST(available_spots + 1, (SELECT total_spots FROM stations WHERE id = OLD.station_id)) WHERE id = OLD.station_id;
        END IF;
    END IF;

    -- Handle charging sessions
    IF TG_TABLE_NAME = 'charging_sessions' THEN
        IF TG_OP = 'INSERT' AND NEW.status = 'active' THEN
            UPDATE charger_connectors SET status = 'occupied' WHERE id = NEW.charger_connector_id;
        ELSIF TG_OP = 'UPDATE' THEN
            IF OLD.status != 'active' AND NEW.status = 'active' THEN
                UPDATE charger_connectors SET status = 'occupied' WHERE id = NEW.charger_connector_id;
            ELSIF OLD.status = 'active' AND NEW.status != 'active' THEN
                UPDATE charger_connectors SET status = 'available' WHERE id = NEW.charger_connector_id;
            END IF;
        ELSIF TG_OP = 'DELETE' AND OLD.status = 'active' THEN
            UPDATE charger_connectors SET status = 'available' WHERE id = OLD.charger_connector_id;
        END IF;
    END IF;

    RETURN COALESCE(NEW, OLD);
END;
$$ language 'plpgsql';

-- Add triggers for availability updates
CREATE TRIGGER trigger_update_station_availability
    AFTER INSERT OR UPDATE OR DELETE ON reservations
    FOR EACH ROW EXECUTE FUNCTION update_station_availability();

CREATE TRIGGER trigger_update_charger_availability
    AFTER INSERT OR UPDATE OR DELETE ON charging_sessions
    FOR EACH ROW EXECUTE FUNCTION update_station_availability();

-- Function to calculate session duration and cost
CREATE OR REPLACE FUNCTION calculate_session_metrics()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.end_time IS NOT NULL AND NEW.start_time IS NOT NULL THEN
        NEW.duration = EXTRACT(EPOCH FROM (NEW.end_time - NEW.start_time)) / 60; -- in minutes

        -- Calculate cost if pricing info exists (simplified calculation)
        IF NEW.energy_delivered IS NOT NULL THEN
            -- This would need to be more sophisticated in a real app
            -- For now, assume a fixed rate of 0.25 CUP per kWh
            NEW.cost = NEW.energy_delivered * 0.25;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add trigger for session calculations
CREATE TRIGGER trigger_calculate_session_metrics
    BEFORE UPDATE ON charging_sessions
    FOR EACH ROW
    WHEN (OLD.end_time IS NULL AND NEW.end_time IS NOT NULL)
    EXECUTE FUNCTION calculate_session_metrics();

-- Function to update station statistics
CREATE OR REPLACE FUNCTION update_station_statistics()
RETURNS TRIGGER AS $$
BEGIN
    -- This would be called periodically to update statistics
    -- For now, just ensure the trigger exists for future implementation
    RETURN COALESCE(NEW, OLD);
END;
$$ language 'plpgsql';

-- =============================================
-- Sample Data (Optional - for testing)
-- =============================================

-- Insert default roles
INSERT INTO roles (name, description) VALUES
('user', 'Regular user'),
('operator', 'Station operator'),
('admin', 'System administrator')
ON CONFLICT (name) DO NOTHING;

-- Insert connector types
INSERT INTO connector_types (name, power_type, max_power_kw, description) VALUES
('Type 2', 'AC', 22.0, 'IEC 62196 Type 2 (Mennekes)'),
('CCS', 'DC', 150.0, 'Combined Charging System'),
('CHAdeMO', 'DC', 100.0, 'CHAdeMO protocol'),
('Tesla SC', 'DC', 150.0, 'Tesla Supercharger'),
('Tesla DC', 'DC', 250.0, 'Tesla Destination Charger')
ON CONFLICT (name) DO NOTHING;

-- Insert operators
INSERT INTO operators (name, website) VALUES
('Tesla', 'https://www.tesla.com'),
('Ionity', 'https://www.ionity.eu'),
('EVgo', 'https://www.evgo.com'),
('ChargePoint', 'https://www.chargepoint.com')
ON CONFLICT (name) DO NOTHING;

-- Insert sample stations with PostGIS geography
INSERT INTO stations (id, osm_id, source, name, location, address, operator_id, total_spots, available_spots, status) VALUES
(uuid_generate_v4(), 1234567890, 'osm', 'Estación Central La Habana', ST_GeogFromText('POINT(-82.3666 23.1136)'), 'Calle 23, Vedado, La Habana', (SELECT id FROM operators WHERE name = 'ChargePoint'), 4, 3, 'available'),
(uuid_generate_v4(), 1234567891, 'osm', 'Centro Comercial Galería Paseo', ST_GeogFromText('POINT(-82.4123 23.1054)'), 'Ave. 3ra, Miramar, La Habana', (SELECT id FROM operators WHERE name = 'EVgo'), 6, 2, 'partially_occupied'),
(uuid_generate_v4(), 1234567892, 'osm', 'Hotel Nacional', ST_GeogFromText('POINT(-82.3567 23.1417)'), 'Calle O, Vedado, La Habana', (SELECT id FROM operators WHERE name = 'Tesla'), 2, 0, 'full')
ON CONFLICT (osm_id) DO NOTHING;

-- Insert sample chargers and connectors for the stations
INSERT INTO chargers (id, station_id, charger_number, max_power_kw, status) VALUES
(uuid_generate_v4(), (SELECT id FROM stations WHERE name = 'Estación Central La Habana'), 'CH-001', 22.0, 'available'),
(uuid_generate_v4(), (SELECT id FROM stations WHERE name = 'Estación Central La Habana'), 'CH-002', 150.0, 'available'),
(uuid_generate_v4(), (SELECT id FROM stations WHERE name = 'Centro Comercial Galería Paseo'), 'CH-003', 100.0, 'occupied')
ON CONFLICT DO NOTHING;

-- Insert charger connectors
INSERT INTO charger_connectors (id, charger_id, connector_type_id, max_power_kw, status) VALUES
(uuid_generate_v4(), (SELECT id FROM chargers WHERE charger_number = 'CH-001'), (SELECT id FROM connector_types WHERE name = 'Type 2'), 22.0, 'available'),
(uuid_generate_v4(), (SELECT id FROM chargers WHERE charger_number = 'CH-002'), (SELECT id FROM connector_types WHERE name = 'CCS'), 150.0, 'available'),
(uuid_generate_v4(), (SELECT id FROM chargers WHERE charger_number = 'CH-003'), (SELECT id FROM connector_types WHERE name = 'CHAdeMO'), 100.0, 'occupied')
ON CONFLICT DO NOTHING;

-- =============================================
-- Useful Views for Analytics
-- =============================================

-- View for station availability
CREATE OR REPLACE VIEW station_availability AS
SELECT
    s.id,
    s.name,
    s.total_spots,
    s.available_spots,
    s.status,
    ROUND((s.available_spots::decimal / s.total_spots) * 100, 2) as availability_percentage,
    ST_AsGeoJSON(s.location) as location_geojson
FROM stations s
WHERE s.is_active = true;

-- View for user charging history
CREATE OR REPLACE VIEW user_charging_history AS
SELECT
    cs.id,
    cs.user_id,
    u.name as user_name,
    cs.station_id,
    s.name as station_name,
    cs.start_time,
    cs.end_time,
    cs.duration,
    cs.energy_delivered,
    cs.cost,
    cs.status
FROM charging_sessions cs
JOIN users u ON cs.user_id = u.id
JOIN stations s ON cs.station_id = s.id
ORDER BY cs.start_time DESC;

-- View for station performance
CREATE OR REPLACE VIEW station_performance AS
SELECT
    s.id,
    s.name,
    COUNT(cs.id) as total_sessions,
    COALESCE(SUM(cs.energy_delivered), 0) as total_energy_delivered,
    COALESCE(AVG(cs.duration), 0) as avg_session_duration,
    COALESCE(AVG(cs.cost), 0) as avg_session_cost,
    COUNT(r.id) as total_reservations
FROM stations s
LEFT JOIN charging_sessions cs ON s.id = cs.station_id AND cs.status = 'completed'
LEFT JOIN reservations r ON s.id = r.station_id
WHERE s.is_active = true
GROUP BY s.id, s.name;

-- =============================================
-- Comments for Documentation
-- =============================================

COMMENT ON TABLE users IS 'User accounts with authentication and profile information';
COMMENT ON TABLE stations IS 'Charging stations with geospatial location using PostGIS';
COMMENT ON TABLE chargers IS 'Individual charging units within stations';
COMMENT ON TABLE charger_connectors IS 'Specific connector types available on chargers';
COMMENT ON TABLE charging_sessions IS 'Actual charging sessions with detailed metrics';
COMMENT ON TABLE payments IS 'Payment transactions for charging services';
COMMENT ON TABLE reviews IS 'User reviews and ratings for stations';
COMMENT ON TABLE notifications IS 'User notifications for various events';

-- =============================================
-- Database Setup Instructions
-- =============================================

/*
To set up this database:

1. Create the database:
   CREATE DATABASE voltway_db;

2. Connect to the database:
   \c voltway_db;

3. Enable required extensions:
   CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
   CREATE EXTENSION IF NOT EXISTS "postgis";

4. Run this schema file

5. Create a database user for the application:
   CREATE USER voltway_app WITH PASSWORD 'admin123';
   GRANT ALL PRIVILEGES ON DATABASE voltway_db TO voltway_app;
   GRANT ALL ON ALL TABLES IN SCHEMA public TO voltway_app;
   GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO voltway_app;

6. For production, consider:
   - Setting up connection pooling (PgBouncer)
   - Configuring backups
   - Setting up monitoring
   - Implementing row-level security if needed
*/