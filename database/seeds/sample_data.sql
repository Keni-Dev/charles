-- Sample air quality readings for testing
-- This generates sample data for the past 7 days

DO $$
DECLARE
    station_rec RECORD;
    current_time TIMESTAMP;
    i INTEGER;
BEGIN
    -- Loop through each station
    FOR station_rec IN SELECT id FROM stations LOOP
        -- Generate readings for the past 7 days (every hour)
        FOR i IN 0..168 LOOP  -- 7 days * 24 hours
            current_time := NOW() - (i || ' hours')::INTERVAL;
            
            INSERT INTO air_quality_readings (
                time,
                station_id,
                pm25,
                pm10,
                co,
                no2,
                so2,
                o3,
                temperature,
                humidity,
                pressure,
                wind_speed,
                wind_direction,
                aqi,
                aqi_category
            ) VALUES (
                current_time,
                station_rec.id,
                -- Random PM2.5 (10-80 µg/m³)
                ROUND((RANDOM() * 70 + 10)::NUMERIC, 2),
                -- Random PM10 (20-150 µg/m³)
                ROUND((RANDOM() * 130 + 20)::NUMERIC, 2),
                -- Random CO (0.5-5 ppm)
                ROUND((RANDOM() * 4.5 + 0.5)::NUMERIC, 2),
                -- Random NO2 (10-80 ppb)
                ROUND((RANDOM() * 70 + 10)::NUMERIC, 2),
                -- Random SO2 (5-50 ppb)
                ROUND((RANDOM() * 45 + 5)::NUMERIC, 2),
                -- Random O3 (20-100 ppb)
                ROUND((RANDOM() * 80 + 20)::NUMERIC, 2),
                -- Random temperature (25-35°C)
                ROUND((RANDOM() * 10 + 25)::NUMERIC, 2),
                -- Random humidity (50-90%)
                ROUND((RANDOM() * 40 + 50)::NUMERIC, 2),
                -- Random pressure (1000-1020 hPa)
                ROUND((RANDOM() * 20 + 1000)::NUMERIC, 2),
                -- Random wind speed (0-15 m/s)
                ROUND((RANDOM() * 15)::NUMERIC, 2),
                -- Random wind direction (0-360°)
                ROUND((RANDOM() * 360)::NUMERIC, 2),
                -- Random AQI (20-150)
                FLOOR(RANDOM() * 130 + 20)::INTEGER,
                -- AQI Category based on value
                CASE 
                    WHEN FLOOR(RANDOM() * 130 + 20) <= 50 THEN 'Good'
                    WHEN FLOOR(RANDOM() * 130 + 20) <= 100 THEN 'Moderate'
                    WHEN FLOOR(RANDOM() * 130 + 20) <= 150 THEN 'Unhealthy for Sensitive Groups'
                    ELSE 'Unhealthy'
                END
            );
        END LOOP;
    END LOOP;
END $$;

-- Insert sample alerts
INSERT INTO alerts (station_id, alert_type, severity, pollutant, value, threshold, message, is_resolved) 
SELECT 
    id,
    'threshold_exceeded',
    'high',
    'PM2.5',
    85.5,
    75.0,
    'PM2.5 levels exceeded threshold',
    FALSE
FROM stations
LIMIT 2;

-- Insert sample predictions
INSERT INTO predictions (station_id, prediction_time, predicted_for, pm25_predicted, pm10_predicted, aqi_predicted, confidence, model_version)
SELECT 
    id,
    NOW(),
    NOW() + INTERVAL '1 hour',
    ROUND((RANDOM() * 70 + 10)::NUMERIC, 2),
    ROUND((RANDOM() * 130 + 20)::NUMERIC, 2),
    FLOOR(RANDOM() * 130 + 20)::INTEGER,
    ROUND((RANDOM() * 0.3 + 0.7)::NUMERIC, 4),
    'v1.0.0'
FROM stations;

COMMIT;
