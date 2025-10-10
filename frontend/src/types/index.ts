// Air quality data types
export interface AirQualityReading {
  id?: number;
  time: string;
  station_id: number;
  pm25: number;
  pm10: number;
  co: number;
  no2: number;
  so2: number;
  o3: number;
  temperature: number;
  humidity: number;
  pressure: number;
  wind_speed: number;
  wind_direction: number;
  aqi: number;
  aqi_category: string;
  created_at?: string;
}

// Station types
export interface Station {
  id: number;
  station_code: string;
  name: string;
  location: string;
  latitude: number;
  longitude: number;
  altitude?: number;
  status: 'active' | 'inactive' | 'maintenance';
  installed_at?: string;
  created_at: string;
  updated_at: string;
}

// Alert types
export interface Alert {
  id: number;
  station_id: number;
  alert_type: string;
  severity: 'low' | 'moderate' | 'high' | 'critical';
  pollutant: string;
  value: number;
  threshold: number;
  message: string;
  is_resolved: boolean;
  created_at: string;
  resolved_at?: string;
  station?: Station;
}

// Prediction types
export interface Prediction {
  id: number;
  station_id: number;
  prediction_time: string;
  predicted_for: string;
  pm25_predicted: number;
  pm10_predicted: number;
  aqi_predicted: number;
  confidence: number;
  model_version: string;
  created_at: string;
}

// User types
export interface User {
  id: number;
  username: string;
  email: string;
  role: 'admin' | 'user' | 'viewer';
  created_at: string;
  updated_at: string;
}

// Auth types
export interface LoginCredentials {
  username: string;
  password: string;
}

export interface AuthResponse {
  token: string;
  user: User;
}

// API Response types
export interface ApiResponse<T> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

// Chart data types
export interface ChartDataPoint {
  time: string;
  value: number;
  label?: string;
}

export interface AQITrend {
  hour: string;
  avg_aqi: number;
  max_aqi: number;
  min_aqi: number;
  station_name?: string;
}

// Map types
export interface MapMarker {
  position: [number, number];
  station: Station;
  currentReading?: AirQualityReading;
}
