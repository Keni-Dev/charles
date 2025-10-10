-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'user' CHECK (role IN ('admin', 'user', 'viewer')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Monitoring stations table
CREATE TABLE IF NOT EXISTS stations (
    id SERIAL PRIMARY KEY,
    station_code VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(200),
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    altitude DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'maintenance')),
    installed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Air quality readings (hypertable for time-series data)
CREATE TABLE IF NOT EXISTS air_quality_readings (
    time TIMESTAMPTZ NOT NULL,
    station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    pm25 DECIMAL(10, 2),
    pm10 DECIMAL(10, 2),
    co DECIMAL(10, 2),
    no2 DECIMAL(10, 2),
    so2 DECIMAL(10, 2),
    o3 DECIMAL(10, 2),
    temperature DECIMAL(5, 2),
    humidity DECIMAL(5, 2),
    pressure DECIMAL(7, 2),
    wind_speed DECIMAL(5, 2),
    wind_direction DECIMAL(5, 2),
    aqi INTEGER,
    aqi_category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Convert to hypertable
SELECT create_hypertable('air_quality_readings', 'time', if_not_exists => TRUE);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_readings_station_time ON air_quality_readings (station_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_readings_aqi_time ON air_quality_readings (aqi, time DESC);

-- Alerts table
CREATE TABLE IF NOT EXISTS alerts (
    id SERIAL PRIMARY KEY,
    station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    alert_type VARCHAR(50) NOT NULL,
    severity VARCHAR(20) CHECK (severity IN ('low', 'moderate', 'high', 'critical')),
    pollutant VARCHAR(20),
    value DECIMAL(10, 2),
    threshold DECIMAL(10, 2),
    message TEXT,
    is_resolved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_alerts_station_created ON alerts (station_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_alerts_unresolved ON alerts (is_resolved, created_at DESC) WHERE is_resolved = FALSE;

-- Predictions table
CREATE TABLE IF NOT EXISTS predictions (
    id SERIAL PRIMARY KEY,
    station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    prediction_time TIMESTAMPTZ NOT NULL,
    predicted_for TIMESTAMPTZ NOT NULL,
    pm25_predicted DECIMAL(10, 2),
    pm10_predicted DECIMAL(10, 2),
    aqi_predicted INTEGER,
    confidence DECIMAL(5, 4),
    model_version VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_predictions_station_time ON predictions (station_id, predicted_for DESC);

-- Audit log table
CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50),
    entity_id INTEGER,
    details JSONB,
    ip_address INET,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_audit_user_created ON audit_logs (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_action_created ON audit_logs (action, created_at DESC);

-- System settings table
CREATE TABLE IF NOT EXISTS system_settings (
    key VARCHAR(100) PRIMARY KEY,
    value TEXT NOT NULL,
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default settings
INSERT INTO system_settings (key, value, description) VALUES
    ('aqi_pm25_threshold_good', '12', 'PM2.5 threshold for Good AQI'),
    ('aqi_pm25_threshold_moderate', '35.4', 'PM2.5 threshold for Moderate AQI'),
    ('aqi_pm25_threshold_unhealthy_sensitive', '55.4', 'PM2.5 threshold for Unhealthy for Sensitive Groups'),
    ('aqi_pm25_threshold_unhealthy', '150.4', 'PM2.5 threshold for Unhealthy AQI'),
    ('aqi_pm25_threshold_very_unhealthy', '250.4', 'PM2.5 threshold for Very Unhealthy AQI'),
    ('alert_email_enabled', 'true', 'Enable email alerts'),
    ('data_retention_days', '365', 'Number of days to retain raw data')
ON CONFLICT (key) DO NOTHING;

-- Create continuous aggregate for hourly averages
CREATE MATERIALIZED VIEW IF NOT EXISTS hourly_air_quality
WITH (timescaledb.continuous) AS
SELECT 
    time_bucket('1 hour', time) AS hour,
    station_id,
    AVG(pm25) as avg_pm25,
    AVG(pm10) as avg_pm10,
    AVG(co) as avg_co,
    AVG(no2) as avg_no2,
    AVG(so2) as avg_so2,
    AVG(o3) as avg_o3,
    AVG(temperature) as avg_temperature,
    AVG(humidity) as avg_humidity,
    AVG(aqi) as avg_aqi,
    MAX(aqi) as max_aqi,
    MIN(aqi) as min_aqi,
    COUNT(*) as reading_count
FROM air_quality_readings
GROUP BY hour, station_id;

-- Add refresh policy for continuous aggregate
SELECT add_continuous_aggregate_policy('hourly_air_quality',
    start_offset => INTERVAL '3 hours',
    end_offset => INTERVAL '1 hour',
    schedule_interval => INTERVAL '1 hour',
    if_not_exists => TRUE);

-- Create continuous aggregate for daily averages
CREATE MATERIALIZED VIEW IF NOT EXISTS daily_air_quality
WITH (timescaledb.continuous) AS
SELECT 
    time_bucket('1 day', time) AS day,
    station_id,
    AVG(pm25) as avg_pm25,
    AVG(pm10) as avg_pm10,
    AVG(co) as avg_co,
    AVG(no2) as avg_no2,
    AVG(so2) as avg_so2,
    AVG(o3) as avg_o3,
    AVG(temperature) as avg_temperature,
    AVG(humidity) as avg_humidity,
    AVG(aqi) as avg_aqi,
    MAX(aqi) as max_aqi,
    MIN(aqi) as min_aqi,
    COUNT(*) as reading_count
FROM air_quality_readings
GROUP BY day, station_id;

-- Add refresh policy for daily aggregate
SELECT add_continuous_aggregate_policy('daily_air_quality',
    start_offset => INTERVAL '3 days',
    end_offset => INTERVAL '1 day',
    schedule_interval => INTERVAL '1 day',
    if_not_exists => TRUE);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_stations_updated_at BEFORE UPDATE ON stations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Data retention policy (keep raw data for 1 year, then compress)
SELECT add_retention_policy('air_quality_readings', INTERVAL '365 days', if_not_exists => TRUE);

-- Compression policy (compress data older than 7 days)
ALTER TABLE air_quality_readings SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'station_id'
);

SELECT add_compression_policy('air_quality_readings', INTERVAL '7 days', if_not_exists => TRUE);

-- Insert sample stations (Bulacan locations)
INSERT INTO stations (station_code, name, location, latitude, longitude, altitude, status) VALUES
    ('MLWS-001', 'Malolos City Hall', 'Malolos City, Bulacan', 14.8433, 120.8114, 5.0, 'active'),
    ('SJDM-001', 'San Jose del Monte', 'San Jose del Monte City, Bulacan', 14.8136, 121.0453, 60.0, 'active'),
    ('MARW-001', 'Marilao Industrial Area', 'Marilao, Bulacan', 14.7581, 120.9489, 10.0, 'active'),
    ('MNCY-001', 'Meycauayan City Center', 'Meycauayan City, Bulacan', 14.7335, 120.9658, 8.0, 'active'),
    ('BULC-001', 'Bulacan Provincial Capitol', 'Malolos City, Bulacan', 14.8453, 120.8105, 5.0, 'active')
ON CONFLICT (station_code) DO NOTHING;

-- Create admin user (password: admin123 - hashed with bcrypt)
-- Note: In production, use proper password hashing
INSERT INTO users (username, email, password_hash, role) VALUES
    ('admin', 'admin@bulacan.gov.ph', '$2b$10$rKvV8YxKLhN5YLV5YxKLhO9YxKLhN5YxKLhN5YxKLhN5YxKLhN5Yu', 'admin')
ON CONFLICT (username) DO NOTHING;

-- Grant permissions
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO postgres;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO postgres;

-- Create views for easier querying
CREATE OR REPLACE VIEW latest_readings AS
SELECT DISTINCT ON (station_id)
    r.*,
    s.station_code,
    s.name as station_name,
    s.location
FROM air_quality_readings r
JOIN stations s ON r.station_id = s.id
ORDER BY station_id, time DESC;

CREATE OR REPLACE VIEW active_alerts AS
SELECT 
    a.*,
    s.station_code,
    s.name as station_name,
    s.location
FROM alerts a
JOIN stations s ON a.station_id = s.id
WHERE a.is_resolved = FALSE
ORDER BY a.created_at DESC;

-- Comments for documentation
COMMENT ON TABLE air_quality_readings IS 'Time-series data for air quality measurements from all stations';
COMMENT ON TABLE stations IS 'Monitoring station information and locations';
COMMENT ON TABLE users IS 'System users with authentication credentials';
COMMENT ON TABLE alerts IS 'Air quality alerts and threshold violations';
COMMENT ON TABLE predictions IS 'ML model predictions for future air quality';
COMMENT ON TABLE audit_logs IS 'System audit trail for all user actions';
