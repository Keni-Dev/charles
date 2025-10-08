# Bulacan Airshed Monitoring System - Development Guide (Option 1: Modern Full-Stack)

## Project Overview
You are helping a BS Math Computer Science thesis team build a comprehensive web-based air quality monitoring system for Bulacan Province, Philippines. The system will monitor, visualize, and analyze air quality data with real-time updates, predictive analytics, and community engagement features.

## Tech Stack
- **Frontend:** React.js + TypeScript + Tailwind CSS
- **Backend:** Node.js + Express.js
- **Database:** PostgreSQL + TimescaleDB extension (for time-series data)
- **Real-time:** Socket.io for live updates
- **Maps:** Leaflet.js with OpenStreetMap
- **Charts:** Recharts
- **ML Service:** Python FastAPI microservice + scikit-learn
- **API Integration:** Axios for PAGASA and DENR-EMB data
- **Deployment:** Frontend (Vercel/Netlify), Backend (Railway/Render), Database (Supabase/Railway)

## Data Specifications
- **Update Frequency:** Every 30 minutes for real-time data (scalable to 15 min later)
- **Historical Data:** Store 2 years of data minimum
- **Locations:** 24 municipalities + 3 cities of Bulacan (27 monitoring points)
- **Pollutants Tracked:** PM2.5, PM10, CO₂, NO₂, SO₂, O₃
- **Weather Data:** Temperature, Humidity, Wind Speed, Wind Direction, Pressure

## Community Features Recommendation
1. **Image Upload:** Yes, allow up to 3 images per report (max 5MB each)
2. **Moderation:** Simple admin review system with approve/reject actions
3. **Report Categories:** Smoke-belching vehicles, Open burning, Industrial emissions, Construction dust, Other
4. **Validation:** GPS-based location tagging, timestamp, optional user contact

---

## PHASE-BY-PHASE DEVELOPMENT GUIDE

### PHASE 0: Project Setup & Environment Configuration (Week 1)

**Objective:** Set up development environment, initialize repositories, and configure essential tools.

#### Step 0.1: Initialize Project Structure
```
airshed-bulacan/
├── frontend/              # React TypeScript app
├── backend/              # Node.js Express API
├── ml-service/           # Python FastAPI for predictions
├── docs/                 # Documentation
└── database/             # SQL scripts and migrations
```

**Tasks:**
1. Create GitHub repository with proper .gitignore files
2. Set up Node.js project for frontend (using Vite + React + TypeScript)
3. Set up Node.js project for backend (Express + TypeScript)
4. Set up Python virtual environment for ML service
5. Install and configure PostgreSQL locally
6. Set up environment variable management (.env files)

**Prompt for Claude:**
```
Help me set up the initial project structure for a Bulacan Airshed Monitoring System. 

Requirements:
- Frontend: React + TypeScript + Vite + Tailwind CSS
- Backend: Node.js + Express + TypeScript
- ML Service: Python FastAPI + scikit-learn
- Database: PostgreSQL with TimescaleDB

Please provide:
1. Complete folder structure with all necessary directories
2. package.json for frontend with all dependencies (React, TypeScript, Tailwind, Axios, Recharts, Leaflet, Socket.io-client)
3. package.json for backend with dependencies (Express, TypeScript, pg, socket.io, cors, dotenv, bcrypt, jsonwebtoken)
4. requirements.txt for Python ML service (FastAPI, scikit-learn, pandas, numpy, uvicorn, joblib)
5. Docker setup files for easy deployment (optional for local dev)
6. .gitignore files for each directory
7. Basic README.md with setup instructions
8. ESLint and Prettier configurations for code quality
```

---

### PHASE 1: Database Design & Setup (Week 1-2)

**Objective:** Create robust database schema to store air quality data, locations, weather data, community reports, and historical records.

#### Step 1.1: Design Database Schema

**Tables Required:**
1. **monitoring_locations** - Store all monitoring points across Bulacan
2. **air_quality_readings** - Time-series data for pollutant measurements
3. **weather_data** - Weather conditions per location and time
4. **community_reports** - User-submitted pollution reports
5. **report_images** - Images attached to community reports
6. **aqi_calculations** - Computed Air Quality Index values
7. **predictions** - ML-generated forecasts
8. **admin_users** - Admin accounts for moderation

**Prompt for Claude:**
```
Design a comprehensive PostgreSQL database schema for the Bulacan Airshed Monitoring System.

Requirements:
1. Create tables for:
   - monitoring_locations (id, name, municipality, latitude, longitude, type, status, created_at)
   - air_quality_readings (id, location_id, timestamp, pm25, pm10, co2, no2, so2, o3, source)
   - weather_data (id, location_id, timestamp, temperature, humidity, wind_speed, wind_direction, pressure)
   - aqi_calculations (id, location_id, timestamp, aqi_value, aqi_category, dominant_pollutant)
   - community_reports (id, location_lat, location_lng, report_type, description, status, created_at, contact_info)
   - report_images (id, report_id, image_url, uploaded_at)
   - predictions (id, location_id, prediction_timestamp, predicted_aqi, confidence_score, created_at)
   - admin_users (id, username, password_hash, email, role, created_at)

2. Enable TimescaleDB extension for time-series optimization on air_quality_readings and weather_data
3. Create proper indexes for query performance
4. Add foreign key constraints and relationships
5. Include sample data insert statements for 27 Bulacan locations
6. Create views for common queries (latest readings per location, daily averages, etc.)
7. Write migration scripts using node-pg-migrate

Provide complete SQL files ready to execute.
```

#### Step 1.2: Set Up Database Connection Layer

**Prompt for Claude:**
```
Create a database connection and query management layer for the backend.

Requirements:
1. Set up pg (node-postgres) connection pool with proper configuration
2. Create database utility functions:
   - Connection management with retry logic
   - Query execution with error handling
   - Transaction support
   - Connection pooling configuration
3. Create TypeScript interfaces/types matching the database schema
4. Implement repository pattern with separate files for each table:
   - LocationsRepository
   - AirQualityRepository
   - WeatherRepository
   - CommunityReportsRepository
   - PredictionsRepository
5. Include environment variable configuration for database credentials
6. Add database health check endpoint
7. Create seed script to populate initial monitoring locations

File structure:
backend/src/database/
  ├── connection.ts
  ├── repositories/
  │   ├── LocationsRepository.ts
  │   ├── AirQualityRepository.ts
  │   └── ...
  ├── types/
  │   └── database.types.ts
  └── seeds/
      └── locations.seed.ts
```

---

### PHASE 2: Backend API Development (Week 2-4)

**Objective:** Build RESTful API endpoints and WebSocket connections for real-time data.

#### Step 2.1: Core Express Server Setup

**Prompt for Claude:**
```
Create the main Express.js server with TypeScript for the Bulacan Airshed API.

Requirements:
1. Set up Express app with:
   - TypeScript configuration
   - CORS middleware (allow frontend origin)
   - Body parser for JSON
   - Error handling middleware
   - Request logging (Morgan)
   - Rate limiting (express-rate-limit)
   - Helmet for security headers
2. Implement proper folder structure:
   backend/src/
     ├── server.ts (entry point)
     ├── app.ts (Express app configuration)
     ├── routes/
     ├── controllers/
     ├── services/
     ├── middleware/
     ├── utils/
     └── types/
3. Create environment configuration handler
4. Add health check and API documentation endpoint
5. Set up error handling with proper HTTP status codes
6. Include TypeScript types for Request/Response objects

Provide complete, production-ready code with comments.
```

#### Step 2.2: Air Quality Data Endpoints

**Prompt for Claude:**
```
Build comprehensive RESTful API endpoints for air quality data management.

Create the following endpoints:

**GET /api/air-quality/current**
- Return latest air quality readings for all locations
- Include AQI calculations and categories
- Response format: Array of location objects with current readings

**GET /api/air-quality/location/:locationId**
- Get current air quality for specific location
- Include historical data for the past 24 hours
- Query params: startDate, endDate for custom range

**GET /api/air-quality/history**
- Retrieve historical data with pagination
- Query params: locationId, startDate, endDate, pollutant, limit, offset
- Support filtering by municipality

**GET /api/air-quality/statistics**
- Calculate statistics: daily avg, weekly avg, monthly avg, min, max
- Query params: locationId, period (daily/weekly/monthly), pollutant

**GET /api/air-quality/heatmap**
- Return data formatted for heatmap visualization
- Include all locations with current AQI values and coordinates

**POST /api/air-quality/readings** (Admin only - for testing)
- Insert new air quality readings
- Validate data format and ranges
- Return inserted record

Requirements:
1. Use controller-service-repository pattern
2. Implement proper error handling
3. Add input validation (express-validator)
4. Include Swagger/OpenAPI documentation comments
5. Add caching for frequently accessed data (node-cache)
6. Implement query optimization for large datasets
7. Create TypeScript interfaces for all request/response types

File structure:
backend/src/
  ├── routes/airQuality.routes.ts
  ├── controllers/airQuality.controller.ts
  ├── services/airQuality.service.ts
  └── validators/airQuality.validator.ts
```

#### Step 2.3: Weather Data Integration Endpoints

**Prompt for Claude:**
```
Create API endpoints for weather data integration and retrieval.

Endpoints needed:
1. GET /api/weather/current - Current weather for all locations
2. GET /api/weather/location/:locationId - Weather for specific location
3. GET /api/weather/forecast - Weather forecast data
4. POST /api/weather/sync - Trigger sync with PAGASA API (admin)

Additional requirements:
1. Create service to fetch data from PAGASA API
2. Implement data transformation to match our schema
3. Add caching mechanism (cache for 30 minutes)
4. Handle API failures gracefully with fallback data
5. Store fetched weather data in database
6. Create correlation analysis between weather and air quality

Include:
- Weather service with PAGASA API integration
- Error handling for external API calls
- Data validation and normalization
- TypeScript types for weather data
```

#### Step 2.4: Community Reports Endpoints

**Prompt for Claude:**
```
Build API endpoints for community pollution reporting feature.

Endpoints:
**POST /api/reports/submit**
- Accept report data: location (lat/lng), type, description, optional contact
- Handle image uploads (use multer, max 3 images, 5MB each)
- Validate and sanitize inputs
- Store images in cloud storage (Cloudinary or similar)
- Return report ID and confirmation

**GET /api/reports**
- List all reports with pagination
- Query params: status, type, municipality, startDate, endDate
- Include image URLs

**GET /api/reports/:reportId**
- Get single report with full details

**PATCH /api/reports/:reportId/status** (Admin only)
- Update report status (pending/approved/rejected)
- Add admin notes

**GET /api/reports/stats**
- Statistics: total reports, by type, by status, by location

Requirements:
1. Implement image upload handling with Multer
2. Add file validation (type, size)
3. Integrate with Cloudinary or similar for image storage
4. Add GPS coordinate validation
5. Implement spam prevention (rate limiting per IP)
6. Create notification system for new reports (optional: email to admin)
7. Sanitize user inputs to prevent XSS

File structure:
backend/src/
  ├── routes/reports.routes.ts
  ├── controllers/reports.controller.ts
  ├── services/reports.service.ts
  ├── middleware/upload.middleware.ts
  └── utils/imageStorage.utils.ts
```

#### Step 2.5: WebSocket Real-Time Updates

**Prompt for Claude:**
```
Implement WebSocket functionality for real-time air quality updates using Socket.io.

Requirements:
1. Set up Socket.io server integrated with Express
2. Create event handlers:
   - 'connection' - Handle new client connections
   - 'subscribe:location' - Subscribe to specific location updates
   - 'unsubscribe:location' - Unsubscribe from location
   - 'subscribe:all' - Subscribe to all locations
   - 'disconnect' - Handle client disconnection

3. Emit events from server:
   - 'airQuality:update' - New air quality reading
   - 'weather:update' - Weather data update
   - 'aqi:alert' - AQI threshold exceeded
   - 'report:new' - New community report submitted

4. Create background job to:
   - Fetch new data every 30 minutes
   - Calculate AQI for new readings
   - Broadcast updates to connected clients
   - Check for alert conditions

5. Implement room-based subscriptions (by municipality/location)
6. Add authentication for admin events
7. Handle connection errors and reconnection logic
8. Add logging for WebSocket events

File structure:
backend/src/
  ├── websocket/
  │   ├── socket.ts
  │   ├── handlers/
  │   │   ├── airQuality.handler.ts
  │   │   └── reports.handler.ts
  │   └── jobs/
  │       └── dataSync.job.ts
```

#### Step 2.6: AQI Calculation Service

**Prompt for Claude:**
```
Create a service to calculate Air Quality Index (AQI) based on Philippine standards.

Requirements:
1. Implement AQI calculation algorithm for:
   - PM2.5 (0-500 scale)
   - PM10 (0-500 scale)
   - CO₂ (concentration to AQI)
   - NO₂ (concentration to AQI)
   - SO₂ (concentration to AQI)
   - O₃ (concentration to AQI)

2. Use Philippine AQI breakpoints and categories:
   - Good (0-50): Green
   - Fair (51-100): Yellow
   - Unhealthy (101-150): Orange
   - Very Unhealthy (151-200): Red
   - Acutely Unhealthy (201-300): Purple
   - Emergency (301+): Maroon

3. Determine dominant pollutant (highest sub-index)
4. Generate health advisory messages for each category
5. Create batch calculation for multiple locations
6. Add caching for calculated values
7. Include unit tests for calculation accuracy

File: backend/src/services/aqi.service.ts

Include:
- Calculation formulas with comments
- TypeScript interfaces for AQI data
- Helper functions for category determination
- Health advisory generator
- Export functions for use in controllers
```

---

### PHASE 3: ML Prediction Service (Week 4-5)

**Objective:** Build Python FastAPI microservice for air quality predictions.

#### Step 3.1: FastAPI Server Setup

**Prompt for Claude:**
```
Create a Python FastAPI microservice for air quality predictions.

Requirements:
1. Set up FastAPI application structure:
   ml-service/
     ├── main.py (FastAPI app)
     ├── models/
     │   ├── train_model.py
     │   └── predict.py
     ├── data/
     │   └── preprocessing.py
     ├── routes/
     │   └── predictions.py
     ├── utils/
     │   └── validators.py
     └── requirements.txt

2. Create endpoints:
   - POST /predict - Generate predictions for location
   - POST /train - Trigger model retraining (admin)
   - GET /health - Health check
   - GET /model/info - Model metadata and accuracy

3. Implement CORS for Node.js backend communication
4. Add request validation with Pydantic models
5. Include error handling and logging
6. Set up model versioning system
7. Create API documentation with FastAPI automatic docs

Provide complete FastAPI application code with proper structure.
```

#### Step 3.2: Data Preprocessing Pipeline

**Prompt for Claude:**
```
Build data preprocessing pipeline for air quality prediction model.

Requirements:
1. Fetch historical data from PostgreSQL database
2. Preprocessing steps:
   - Handle missing values (interpolation for time-series)
   - Feature engineering:
     * Hour of day, day of week, month, season
     * Rolling averages (3h, 6h, 12h, 24h)
     * Lag features (previous 1h, 3h, 6h readings)
     * Weather features normalization
     * Interaction features (temp * humidity, wind impact)
   - Outlier detection and handling
   - Feature scaling (StandardScaler)
   - Train-test split with temporal ordering

3. Create features:
   - Previous air quality readings (lag features)
   - Weather conditions (temperature, humidity, wind, pressure)
   - Temporal features (hour, day, weekday, month, season)
   - Location features (municipality, type)

4. Save preprocessor pipeline for deployment
5. Include data quality checks
6. Generate dataset statistics and visualizations

File: ml-service/data/preprocessing.py

Include:
- Pandas-based data processing
- scikit-learn preprocessing pipeline
- Feature importance analysis
- Data validation functions
- Export preprocessed data for training
```

#### Step 3.3: Model Training - Simple Regression Approach

**Prompt for Claude:**
```
Implement air quality prediction model using simple regression techniques.

Model Requirements:
1. Use **Random Forest Regressor** as primary model (good balance of simplicity and performance)
2. Train separate models for:
   - 3-hour ahead predictions
   - 6-hour ahead predictions
   - 24-hour ahead predictions
   - 72-hour ahead predictions

3. Target variable: Future AQI value
4. Features: Preprocessed data from previous step

5. Training process:
   - Load preprocessed data
   - Split: 80% train, 20% test (temporal split)
   - Hyperparameter tuning using GridSearchCV:
     * n_estimators: [100, 200, 300]
     * max_depth: [10, 20, 30, None]
     * min_samples_split: [2, 5, 10]
   - Cross-validation with time-series split
   - Evaluate metrics: MAE, RMSE, R², MAPE

6. Model persistence:
   - Save trained model using joblib
   - Save preprocessing pipeline
   - Save feature names and importance
   - Version models with timestamps

7. Generate training report:
   - Model performance metrics
   - Feature importance plot
   - Prediction vs actual plot
   - Residual analysis

File: ml-service/models/train_model.py

Alternative simpler model for comparison:
- Linear Regression with polynomial features
- Compare performance and choose better model

Include:
- Complete training script
- Model evaluation code
- Visualization functions
- Model saving/loading utilities
```

#### Step 3.4: Prediction API Implementation

**Prompt for Claude:**
```
Implement prediction functionality in FastAPI service.

Create endpoint: POST /predict

Input:
{
  "location_id": "string",
  "forecast_hours": [3, 6, 24, 72]
}

Process:
1. Fetch latest air quality and weather data for location
2. Prepare features using saved preprocessing pipeline
3. Load appropriate trained model
4. Generate predictions for requested timeframes
5. Calculate confidence scores
6. Return formatted predictions

Output:
{
  "location_id": "string",
  "predictions": [
    {
      "timestamp": "ISO datetime",
      "predicted_aqi": number,
      "predicted_category": "string",
      "confidence_score": number,
      "dominant_pollutant": "string"
    }
  ],
  "model_info": {
    "model_type": "Random Forest",
    "trained_on": "datetime",
    "accuracy_metrics": {...}
  }
}

Requirements:
1. Implement prediction logic with error handling
2. Handle missing data gracefully
3. Add input validation
4. Cache predictions for 30 minutes
5. Log all prediction requests
6. Handle model loading errors with fallback

File: ml-service/models/predict.py

Include:
- Complete prediction pipeline
- Error handling
- Caching mechanism
- Response formatting
```

---

### PHASE 4: Frontend Development (Week 5-8)

**Objective:** Build responsive React frontend with real-time visualization.

#### Step 4.1: Frontend Project Setup & Routing

**Prompt for Claude:**
```
Set up React + TypeScript frontend with routing and base layout.

Requirements:
1. Initialize Vite + React + TypeScript project
2. Install and configure:
   - React Router v6
   - Tailwind CSS
   - Axios for API calls
   - Socket.io-client
   - React Query (TanStack Query) for data fetching
   - Zustand or Context API for state management
   - date-fns for date formatting

3. Create routing structure:
   - / (Home - Dashboard)
   - /map (Interactive Map)
   - /locations (All Locations List)
   - /location/:id (Detailed Location View)
   - /forecast (Air Quality Forecast)
   - /reports (Community Reports)
   - /reports/new (Submit New Report)
   - /trends (Historical Trends & Analytics)
   - /about (About the Project)
   - /admin (Admin Dashboard - optional)

4. Create base layout component with:
   - Responsive navigation header
   - Footer with credits
   - Mobile-friendly hamburger menu
   - Breadcrumb navigation
   - Loading states

5. Set up global styles and Tailwind configuration
6. Create environment configuration for API URLs
7. Set up TypeScript types for API responses

File structure:
frontend/src/
  ├── main.tsx
  ├── App.tsx
  ├── routes/
  ├── pages/
  ├── components/
  │   ├── layout/
  │   ├── ui/ (reusable UI components)
  │   └── features/ (feature-specific components)
  ├── services/
  │   └── api.ts
  ├── hooks/
  ├── types/
  ├── utils/
  └── assets/

Provide complete setup with routing implementation.
```

#### Step 4.2: API Service Layer & Data Fetching

**Prompt for Claude:**
```
Create comprehensive API service layer for frontend.

Requirements:
1. Set up Axios instance with:
   - Base URL configuration
   - Request interceptors (add auth headers)
   - Response interceptors (handle errors)
   - Timeout configuration
   - Retry logic for failed requests

2. Create API service modules:

**airQualityService.ts**
- getCurrentAirQuality()
- getLocationAirQuality(locationId)
- getAirQualityHistory(params)
- getAirQualityStatistics(params)
- getHeatmapData()

**weatherService.ts**
- getCurrentWeather()
- getLocationWeather(locationId)
- getWeatherForecast()

**locationsService.ts**
- getAllLocations()
- getLocationById(id)
- getMunicipalityLocations(municipality)

**reportsService.ts**
- submitReport(data)
- getAllReports(params)
- getReportById(id)
- getReportStatistics()

**predictionsService.ts**
- getPredictions(locationId, hours)
- getLocationForecast(locationId)

3. Set up React Query hooks:
- useCurrentAirQuality()
- useLocationData(locationId)
- useWeatherData()
- usePredictions(locationId)

4. Create WebSocket connection manager:
- Connect/disconnect handling
- Subscribe to real-time updates
- Emit events
- Handle reconnection
- Update React Query cache on new data

5. Implement error handling:
- Network errors
- API errors
- Display user-friendly messages
- Retry mechanisms

6. Add TypeScript interfaces for all API responses

File structure:
frontend/src/
  ├── services/
  │   ├── api.ts (Axios instance)
  │   ├── airQuality.service.ts
  │   ├── weather.service.ts
  │   ├── locations.service.ts
  │   ├── reports.service.ts
  │   └── predictions.service.ts
  ├── hooks/
  │   ├── useRealTime.ts (WebSocket hook)
  │   └── useApi.ts (React Query hooks)
  └── types/
      └── api.types.ts

Provide complete implementation with TypeScript types.
```

#### Step 4.3: Real-Time Air Quality Dashboard (Homepage)

**Prompt for Claude:**
```
Create the main dashboard page with real-time air quality overview.

Page: frontend/src/pages/Dashboard.tsx

Components to build:

1. **Hero Section**
   - Large AQI display for overall Bulacan
   - Color-coded background based on AQI level
   - Current timestamp
   - Brief health advisory

2. **Quick Stats Cards**
   - Grid of cards showing:
     * Average AQI across all locations
     * Number of unhealthy locations
     * Dominant pollutant
     * Weather summary
   - Animated numbers counting up
   - Icons for each metric

3. **Location Cards Grid**
   - Display all 27 locations as cards
   - Each card shows:
     * Location name
     * Current AQI with color badge
     * Main pollutant level
     * Trend indicator (improving/worsening)
     * Last updated timestamp
   - Click to navigate to detailed view
   - Real-time updates via WebSocket
   - Skeleton loading states

4. **Recent Alerts Banner**
   - Show locations with unhealthy AQI
   - Dismissible alert component
   - Animated entrance

5. **Mini Map Preview**
   - Small interactive map with location pins
   - Color-coded by AQI
   - Click to go to full map view

Requirements:
- Fully responsive (mobile, tablet, desktop)
- Real-time updates with smooth animations
- Loading states with skeletons
- Error handling with retry options
- Use Tailwind CSS for styling
- Accessibility features (ARIA labels)
- Performance optimized (React.memo where needed)

Create reusable components:
- <AQIBadge /> - Color-coded AQI indicator
- <LocationCard /> - Single location display
- <StatCard /> - Statistics display
- <HealthAdvisory /> - Health message display
- <LoadingSkeleton /> - Loading placeholder

Provide complete, production-ready code with TypeScript.
```

#### Step 4.4: Interactive Airshed Map

**Prompt for Claude:**
```
Build interactive map page with Leaflet.js for visualizing air quality across Bulacan.

Page: frontend/src/pages/MapView.tsx

Requirements:

1. **Map Setup**
   - Use Leaflet.js with React-Leaflet wrapper
   - Center on Bulacan coordinates (14.7942° N, 120.8803° E)
   - OpenStreetMap tiles
   - Zoom controls
   - Current location button
   - Fullscreen toggle

2. **Heatmap Layer**
   - Visualize pollution intensity using leaflet-heat plugin
   - Color gradient: green (good) → yellow → orange → red → purple (hazardous)
   - Toggle heatmap on/off
   - Adjustable intensity/radius

3. **Location Markers**
   - Custom markers for each monitoring location
   - Color-coded by current AQI
   - Marker clustering for zoom out view
   - Pulse animation for unhealthy locations
   - Click marker to open popup with:
     * Location name
     * Current AQI and category
     * Pollutant breakdown
     * "View Details" button
     * Mini chart of 24h trend

4. **Map Controls Sidebar**
   - Layer toggles (heatmap, markers, weather overlay)
   - Filter by municipality dropdown
   - Filter by AQI level checkboxes
   - Legend showing color meanings
   - Export map as image button

5. **Weather Overlay** (Optional)
   - Wind direction arrows
   - Temperature zones
   - Toggle on/off

6. **Mobile Optimization**
   - Collapsible sidebar on mobile
   - Touch-friendly controls
   - Responsive map height

7. **Real-Time Updates**
   - Update markers and heatmap when new data arrives
   - Smooth transitions
   - Show "Updated" notification

Components to create:
- <MapContainer /> - Main map component
- <LocationMarker /> - Custom marker
- <HeatmapLayer /> - Heatmap visualization
- <MapControls /> - Sidebar controls
- <MapLegend /> - Color legend
- <LocationPopup /> - Marker popup content

File structure:
frontend/src/
  ├── pages/
  │   └── MapView.tsx
  └── components/
      └── map/
          ├── MapContainer.tsx
          ├── LocationMarker.tsx
          ├── HeatmapLayer.tsx
          ├── MapControls.tsx
          └── MapLegend.tsx

Provide complete implementation with TypeScript and Tailwind CSS.
```

#### Step 4.5: Location Detail Page

**Prompt for Claude:**
```
Create detailed location view page showing comprehensive air quality data for a single monitoring station.

Page: frontend/src/pages/LocationDetail.tsx
Route: /location/:id

Sections to build:

1. **Header Section**
   - Location name and municipality
   - Breadcrumb navigation
   - Share button
   - Favorite/bookmark button

2. **Current Status Card**
   - Large AQI display with color coding
   - AQI category (Good, Fair, Unhealthy, etc.)
   - Health advisory message
   - Last updated timestamp
   - Trend indicator (compared to yesterday)

3. **Pollutant Breakdown**
   - Individual cards for each pollutant:
     * PM2.5, PM10, CO₂, NO₂, SO₂, O₃
     * Current value with unit
     * Progress bar showing level (0-500 scale)
     * Color coding
     * Standard limit indicator
     * Percentage of safe limit

4. **24-Hour Trend Chart**
   - Line chart showing AQI over past 24 hours
   - Use Recharts
   - Color-coded background zones (good, fair, unhealthy)
   - Interactive tooltip
   - Time axis (hourly)
   - Responsive design

5. **Weather Conditions Card**
   - Current temperature, humidity
   - Wind speed and direction (compass icon)
   - Pressure
   - Weather icon
   - Correlation note: "High humidity may increase PM2.5 levels"

6. **Historical Data Tabs**
   - Tab 1: 24 Hours (hourly data)
   - Tab 2: 7 Days (daily averages)
   - Tab 3: 30 Days (daily averages)
   - Charts for each timeframe
   - Export data as CSV button

7. **Forecast Section**
   - 3-hour, 6-hour, 24-hour, 72-hour predictions
   - Display predicted AQI and category
   - Confidence indicator
   - Timeline visualization

8. **Nearby Locations**
   - List of 3-5 nearest monitoring stations
   - Show their current AQI
   - Quick navigation links

9. **Community Reports for Area**
   - Show recent reports within 5km radius
   - Display count and types
   - Link to reports page

Requirements:
- Fully responsive
- Real-time data updates
- Loading states for each section
- Error handling
- Print-friendly layout
- Accessibility features
- Performance optimized (code splitting)

Components to create:
- <CurrentStatus /> - AQI display
- <PollutantCard /> - Single pollutant view
- <TrendChart /> - Historical chart
- <WeatherCard /> - Weather info
- <ForecastTimeline /> - Predictions display
- <NearbyLocations /> - Nearby stations list

Provide complete page implementation with all components and TypeScript types.
```

#### Step 4.6: Air Quality Forecast Page

**Prompt for Claude:**
```
Build forecast page showing predicted air quality for the next 72 hours across all locations.

Page: frontend/src/pages/Forecast.tsx

Features to implement:

1. **Location Selector**
   - Dropdown to select specific location or "All Locations"
   - Search/filter functionality
   - Quick select by municipality

2. **Forecast Timeline**
   - Visual timeline showing predictions for:
     * Next 3 hours
     * Next 6 hours
     * Next 24 hours
     * Next 72 hours
   - Each time slot shows:
     * Predicted AQI value and category
     * Color-coded background
     * Confidence score indicator
     * Dominant pollutant expected
   - Horizontal scrollable on mobile

3. **Forecast Charts**
   - Line chart showing predicted AQI trend over 72 hours
   - Comparison with historical averages
   - Confidence interval shading
   - Interactive tooltips
   - Toggle between locations

4. **Model Information Card**
   - Model type used (Random Forest)
   - Accuracy metrics (MAE, RMSE)
   - Last trained date
   - Confidence explanation
   - "Learn More" expandable section

5. **Factors Affecting Forecast**
   - Display key factors:
     * Expected weather conditions
     * Historical patterns
     * Day of week patterns
     * Seasonal trends
   - Icon-based visualization

6. **Alert Predictions**
   - Highlight if unhealthy levels expected
   - Show specific times of concern
   - Recommended precautions
   - Option to enable notifications

7. **Comparison View**
   - Compare forecasts across multiple locations
   - Side-by-side charts
   - Select up to 4 locations

8. **Download Forecast**
   - Export as PDF
   - Export as CSV
   - Share via link

Requirements:
- Auto-refresh every 30 minutes
- Loading states
- Error handling with retry
- Mobile-responsive
- Accessible charts
- Clear visual hierarchy

Components:
- <ForecastSelector /> - Location selection
- <ForecastTimeline /> - Timeline view
- <ForecastChart /> - Prediction chart
- <ModelInfo /> - ML model details
- <ForecastAlert /> - Warning display
- <ComparisonView /> - Multi-location compare

Provide complete implementation.
```

#### Step 4.7: Community Reports Page

**Prompt for Claude:**
```
Create community reports page for viewing and submitting pollution reports.

Pages to build:

**A. Reports List Page** (frontend/src/pages/Reports.tsx)

1. **Filters and Search**
   - Search by description
   - Filter by report type (smoke-belching, open burning, industrial, construction, other)
   - Filter by status (pending, approved, rejected)
   - Filter by municipality
   - Date range selector
   - Sort by (newest, oldest, most reported)

2. **Reports Grid/List View**
   - Toggle between grid and list view
   - Each report card shows:
     * Report type icon
     * Location (municipality, barangay)
     * Description preview
     * Images thumbnail gallery
     * Status badge
     * Timestamp (relative time)
     * View details button
   - Pagination or infinite scroll
   - Empty state when no reports

3. **Statistics Dashboard**
   - Total reports count
   - Reports by type (pie chart)
   - Reports by status
   - Most reported municipalities
   - Trend over time (line chart)

4. **Map View Option**
   - Show reports as markers on map
   - Color-coded by type
   - Cluster markers
   - Click to view report details

**B. Submit Report Page** (frontend/src/pages/SubmitReport.tsx)

Form sections:

1. **Location Selection**
   - Interactive map to pin exact location
   - Or use current GPS location button
   - Municipality and barangay auto-filled
   - Manual address input option

2. **Report Type Selection**
   - Radio buttons with icons:
     * Smoke-belching vehicle
     * Open burning
     * Industrial emissions
     * Construction dust
     * Other (specify)

3. **Description**
   - Textarea (max 500 characters)
   - Character counter
   - Helpful prompts: "Describe what you observed..."

4. **Photo Upload**
   - Drag-and-drop or click to upload
   - Preview thumbnails
   - Up to 3 images
   - Max 5MB per image
   - Image compression before upload
   - Delete uploaded images

5. **Contact Information** (Optional)
   - Name
   - Email or phone (for follow-up)
   - Privacy notice

6. **Submit Button**
   - Validate all fields
   - Show loading state
   - Success confirmation with report ID
   - Option to view submitted report

**C. Report Detail Modal/Page**

- Full report information
- Image gallery (lightbox)
- Location on map
- Status history
- Admin notes (if approved/rejected)
- Similar reports nearby

Requirements:
- Form validation with error messages
- Image optimization
- Offline support (save draft)
- Success/error notifications
- Mobile-friendly file upload
- Accessibility (keyboard navigation, screen readers)
- CAPTCHA to prevent spam (optional)

Components:
- <ReportCard /> - Single report display
- <ReportFilters /> - Filter sidebar
- <ReportForm /> - Submission form
- <ImageUploader /> - Multi-image upload
- <LocationPicker /> - Map-based location selector
- <ReportStats /> - Statistics dashboard
- <ReportDetail /> - Full report view

Provide complete implementation with validation and TypeScript types.
```

#### Step 4.8: Historical Trends & Analytics Page

**Prompt for Claude:**
```
Build analytics page showing historical trends and patterns in air quality data.

Page: frontend/src/pages/TrendsAnalytics.tsx

Sections to implement:

1. **Date Range Selector**
   - Preset ranges: Last 7 days, Last 30 days, Last 3 months, Last year, Custom range
   - Date picker for custom range
   - Apply/reset buttons

2. **Location Selector**
   - Select single location or compare multiple (up to 4)
   - "All Bulacan" aggregate option
   - Municipality grouping

3. **Overview Statistics Cards**
   - Average AQI for selected period
   - Best day (lowest AQI)
   - Worst day (highest AQI)
   - Days exceeding unhealthy levels
   - Improvement/decline percentage vs previous period

4. **AQI Trend Chart**
   - Line chart showing daily average AQI
   - Multiple lines for location comparison
   - Color-coded zones (good, fair, unhealthy, etc.)
   - Annotations for significant events
   - Export chart as image

5. **Pollutant Distribution**
   - Stacked area chart or line chart for each pollutant over time
   - Toggle pollutants on/off
   - Show PM2.5, PM10, CO₂, NO₂, SO₂, O₃
   - Legend with current values

6. **Heatmap Calendar View**
   - Calendar grid showing AQI for each day
   - Color-coded by level
   - Click day to see details
   - Identify patterns (weekday vs weekend)

7. **Time-of-Day Analysis**
   - Chart showing average AQI by hour of day
   - Identify peak pollution hours
   - Separate lines for weekday vs weekend
   - Use 24-hour format

8. **Seasonal Patterns**
   - Bar chart showing average AQI by month
   - Compare year-over-year if data available
   - Identify seasonal trends

9. **Weather Correlation Analysis**
   - Scatter plot: AQI vs Temperature
   - Scatter plot: AQI vs Humidity
   - Scatter plot: AQI vs Wind Speed
   - Correlation coefficients displayed
   - Insights text based on correlations

10. **Municipality Rankings**
    - Bar chart ranking municipalities by average AQI
    - Best to worst air quality
    - Sortable table view option
    - Export to CSV

11. **Dominant Pollutant Analysis**
    - Pie chart showing frequency of each pollutant being dominant
    - Bar chart showing average levels by pollutant
    - Trend over time

12. **Data Quality Indicator**
    - Show data completeness percentage
    - Gaps in data visualization
    - Note any periods with missing data

Requirements:
- Interactive charts (zoom, pan, hover)
- Export all charts and data
- Print-friendly layout
- Loading states for heavy computations
- Mobile-responsive charts
- Color-blind friendly palettes
- Accessible data tables as alternative

Components:
- <DateRangePicker /> - Date selection
- <TrendChart /> - Line chart component
- <HeatmapCalendar /> - Calendar view
- <CorrelationChart /> - Scatter plots
- <RankingChart /> - Bar chart rankings
- <PollutantDistribution /> - Stacked chart
- <DataExporter /> - Export functionality

Use Recharts for all visualizations. Provide complete implementation.
```

#### Step 4.9: Educational Hub Page

**Prompt for Claude:**
```
Create educational content page to inform users about air quality and health.

Page: frontend/src/pages/EducationalHub.tsx

Sections:

1. **Hero Section**
   - Title: "Understanding Air Quality in Bulacan"
   - Engaging background image
   - Scroll down indicator

2. **What is Air Quality Index (AQI)?**
   - Infographic explaining AQI scale (0-500)
   - Color-coded categories with meanings
   - Interactive slider to explore different AQI levels
   - Health implications for each level

3. **Understanding Pollutants**
   - Accordion or tab interface for each pollutant:
     * PM2.5 - What it is, sources, health effects
     * PM10 - What it is, sources, health effects
     * CO₂ - What it is, sources, health effects
     * NO₂ - What it is, sources, health effects
     * SO₂ - What it is, sources, health effects
     * O₃ - What it is, sources, health effects
   - Icons and simple illustrations
   - Common sources in Bulacan context

4. **Health Effects**
   - Interactive human body diagram
   - Click body parts to see air pollution effects
   - Short-term vs long-term effects
   - Vulnerable groups (children, elderly, asthmatics)

5. **What You Can Do**
   - Personal actions accordion:
     * When AQI is Good (0-50)
     * When AQI is Fair (51-100)
     * When AQI is Unhealthy (101-150)
     * When AQI is Very Unhealthy (151-200)
     * When AQI is Hazardous (201+)
   - Downloadable checklist PDF
   - Share tips on social media

6. **Reduce Your Contribution**
   - Tips to reduce personal emissions:
     * Transportation choices
     * Energy conservation
     * Waste management
     * Supporting clean initiatives
   - Gamified tracker (optional)

7. **Bulacan-Specific Insights**
   - Major pollution sources in Bulacan
   - Industrial zones map
   - Government initiatives
   - Local success stories

8. **FAQ Section**
   - Expandable FAQ items:
     * How is air quality measured?
     * How often is data updated?
     * Why does AQI vary by location?
     * What are safe outdoor activity levels?
     * How to protect yourself from pollution?
   - Search functionality

9. **Resources & Links**
   - Links to:
     * DENR-EMB website
     * PAGASA
     * WHO air quality guidelines
     * Local health departments
     * Research papers
   - Downloadable resources

10. **Interactive Quiz**
    - "Test Your Air Quality Knowledge"
    - 10 questions with immediate feedback
    - Educational explanations for each answer
    - Score and share result

Requirements:
- Engaging, visually appealing design
- Simple language (avoid jargon)
- Mobile-responsive
- Accessible (ARIA labels, keyboard navigation)
- Print-friendly fact sheets
- Shareable content
- Bilingual support (English and Tagalog) - optional

Components:
- <AQIExplainer /> - Interactive AQI slider
- <PollutantAccordion /> - Pollutant details
- <BodyDiagram /> - Interactive health effects
- <ActionGuide /> - Personalized recommendations
- <FAQSection /> - FAQ component
- <InteractiveQuiz /> - Quiz component

Provide complete implementation with engaging content.
```

#### Step 4.10: Responsive UI Components Library

**Prompt for Claude:**
```
Create a comprehensive library of reusable UI components used throughout the application.

Components to build in frontend/src/components/ui/:

1. **<Button />**
   - Variants: primary, secondary, outline, ghost, danger
   - Sizes: small, medium, large
   - States: default, hover, active, disabled, loading
   - Icon support (left/right)
   - Full width option
   - TypeScript props interface

2. **<Card />**
   - Base card with shadow
   - Optional header, body, footer sections
   - Hover effects
   - Clickable variant
   - Loading state

3. **<Badge />**
   - Color variants matching AQI categories
   - Sizes: small, medium, large
   - Rounded or square
   - With icon option

4. **<Modal />**
   - Overlay with backdrop
   - Close button
   - Header, body, footer slots
   - Size options
   - Animation (fade in/out)
   - Keyboard navigation (ESC to close)
   - Focus trap

5. **<Dropdown />**
   - Select input with custom styling
   - Multi-select option
   - Search/filter
   - Custom option renderer
   - Keyboard navigation

6. **<Tabs />**
   - Horizontal and vertical layouts
   - Active tab indicator
   - Lazy loading content
   - URL hash sync option

7. **<Accordion />**
   - Expandable sections
   - Single or multiple expand
   - Smooth animations
   - Custom icons

8. **<Toast/Notification />**
   - Success, error, warning, info variants
   - Auto-dismiss with timer
   - Manual close button
   - Queue multiple toasts
   - Position options (top, bottom, left, right)

9. **<Skeleton />**
   - Loading placeholder
   - Variants: text, circle, rectangle
   - Pulse animation
   - Custom dimensions

10. **<Tooltip />**
    - Hover/click trigger
    - Position: top, bottom, left, right
    - Arrow indicator
    - Custom styling

11. **<Spinner />**
    - Loading indicator
    - Multiple styles
    - Size options
    - Color customization

12. **<ProgressBar />**
    - Linear progress indicator
    - Percentage display
    - Color customization
    - Animated

13. **<Pagination />**
    - Page numbers
    - Next/Previous buttons
    - Jump to page input
    - Results per page selector

14. **<SearchInput />**
    - Input with search icon
    - Clear button
    - Debounced onChange
    - Loading state

15. **<DatePicker />**
    - Calendar UI
    - Date range selection
    - Min/max date constraints
    - Custom date format

Requirements:
- Fully TypeScript typed with props interfaces
- Tailwind CSS styling
- Accessibility (ARIA attributes)
- Keyboard navigation
- Responsive design
- Storybook documentation (optional)
- Unit tests (optional)
- Consistent design system

File structure:
frontend/src/components/ui/
  ├── Button.tsx
  ├── Card.tsx
  ├── Badge.tsx
  ├── Modal.tsx
  ├── Dropdown.tsx
  ├── Tabs.tsx
  ├── Accordion.tsx
  ├── Toast.tsx
  ├── Skeleton.tsx
  ├── Tooltip.tsx
  ├── Spinner.tsx
  ├── ProgressBar.tsx
  ├── Pagination.tsx
  ├── SearchInput.tsx
  └── DatePicker.tsx

Provide complete implementation of all components with TypeScript and examples of usage.
```

---

### PHASE 5: External API Integration (Week 8-9)

**Objective:** Integrate real data from PAGASA and DENR-EMB APIs.

#### Step 5.1: PAGASA API Integration

**Prompt for Claude:**
```
Implement integration with PAGASA weather API for real-time weather data.

Requirements:

1. **Research PAGASA API**
   - Document available endpoints
   - Authentication requirements
   - Rate limits
   - Data format and structure
   - Update frequency

2. **Create PAGASA Service** (backend/src/services/pagasa.service.ts)
   
Functions needed:
- fetchCurrentWeather(location) - Get current weather for location
- fetchWeatherForecast(location, days) - Get forecast
- parseWeatherData(rawData) - Transform to our schema
- handleAPIErrors() - Error handling and retries

3. **Data Mapping**
   Map PAGASA data fields to our database schema:
   - Temperature (°C)
   - Humidity (%)
   - Wind speed (km/h)
   - Wind direction (degrees)
   - Atmospheric pressure (hPa)
   - Weather condition description

4. **Scheduled Sync Job**
   - Create cron job to fetch weather data every 30 minutes
   - Use node-cron or similar
   - Update all 27 Bulacan locations
   - Log sync status and errors
   - Notify admin on repeated failures

5. **Fallback Strategy**
   - If PAGASA API fails, use OpenWeatherMap API as backup
   - Cache last successful data
   - Display "delayed data" warning to users

6. **Testing**
   - Mock API responses for development
   - Test error scenarios
   - Validate data quality

File structure:
backend/src/
  ├── services/
  │   ├── pagasa.service.ts
  │   └── openweather.service.ts (fallback)
  ├── jobs/
  │   └── weatherSync.job.ts
  └── utils/
      └── weatherMapper.utils.ts

Include complete implementation with error handling and logging.
```

#### Step 5.2: DENR-EMB API Integration

**Prompt for Claude:**
```
Implement integration with DENR-EMB for official air quality data.

Requirements:

1. **DENR-EMB API Research**
   - Identify available air quality monitoring endpoints
   - Authentication and API keys
   - Data coverage in Bulacan
   - Update frequency
   - Available pollutants

2. **Create DENR Service** (backend/src/services/denr.service.ts)

Functions:
- fetchAirQualityData(location) - Get air quality readings
- fetchHistoricalData(location, dateRange) - Historical data
- parseDENRData(rawData) - Transform to our schema
- validateDataQuality() - Check for anomalies

3. **Data Integration**
   Map DENR data to our pollutants:
   - PM2.5 (μg/m³)
   - PM10 (μg/m³)
   - CO₂ (ppm)
   - NO₂ (ppb)
   - SO₂ (ppb)
   - O₃ (ppb)

4. **Sync Strategy**
   - Fetch data every 30 minutes
   - Check for new stations/locations
   - Update existing records or insert new
   - Calculate AQI from pollutant levels
   - Trigger WebSocket updates to clients

5. **Data Validation**
   - Check for unrealistic values
   - Flag missing data
   - Compare with previous readings for anomalies
   - Log data quality issues

6. **Hybrid Approach**
   - Combine DENR official data with simulated data
   - Clearly mark data sources in UI
   - Prioritize official data when available

7. **Admin Dashboard**
   - View sync status
   - Manual trigger sync
   - View API health and errors
   - Data quality reports

File structure:
backend/src/
  ├── services/
  │   └── denr.service.ts
  ├── jobs/
  │   └── airQualitySync.job.ts
  ├── utils/
  │   └── dataValidator.utils.ts
  └── middleware/
      └── dataSource.middleware.ts (mark data sources)

Provide implementation with comprehensive error handling.
```

---

### PHASE 6: Testing & Quality Assurance (Week 9-10)

**Objective:** Ensure application reliability through comprehensive testing.

#### Step 6.1: Backend Unit & Integration Tests

**Prompt for Claude:**
```
Create comprehensive test suite for backend API using Jest and Supertest.

Test structure:
backend/tests/
  ├── unit/
  │   ├── services/
  │   ├── utils/
  │   └── repositories/
  └── integration/
      └── api/

Tests to write:

1. **AQI Calculation Service Tests** (unit)
   - Test AQI calculation for each pollutant
   - Test category determination
   - Test edge cases (0 values, max values)
   - Test dominant pollutant logic
   - Test health advisory generation

2. **Repository Tests** (unit)
   - Test CRUD operations
   - Test query filters
   - Test data validation
   - Mock database connections

3. **API Endpoint Tests** (integration)
   - GET /api/air-quality/current
   - GET /api/air-quality/location/:id
   - GET /api/air-quality/history
   - POST /api/reports/submit
   - All other endpoints

4. **WebSocket Tests**
   - Test connection/disconnection
   - Test subscription logic
   - Test event emissions
   - Test authentication

5. **External API Integration Tests**
   - Mock PAGASA API responses
   - Mock DENR API responses
   - Test error handling
   - Test data transformation

6. **Test Data Fixtures**
   - Create realistic test data
   - Seed test database
   - Clean up after tests

Setup:
- Configure Jest
- Set up test database
- Create test utilities
- Add test scripts to package.json

Provide complete test implementation with good coverage (aim for 80%+).
```

#### Step 6.2: Frontend Testing

**Prompt for Claude:**
```
Create frontend test suite using Jest, React Testing Library, and Cypress.

Test structure:
frontend/tests/
  ├── unit/
  │   ├── components/
  │   ├── hooks/
  │   └── utils/
  ├── integration/
  └── e2e/ (Cypress)

Tests to write:

1. **Component Tests** (unit)
   - <AQIBadge /> - Correct colors for AQI levels
   - <LocationCard /> - Displays data correctly
   - <TrendChart /> - Renders chart with data
   - <ReportForm /> - Validation works
   - All UI components

2. **Hook Tests** (unit)
   - useCurrentAirQuality() - Data fetching
   - useRealTime() - WebSocket connection
   - Custom hooks logic

3. **Service Tests** (unit)
   - API service functions
   - Mock axios responses
   - Error handling

4. **Integration Tests**
   - Dashboard page renders with data
   - Map displays markers correctly
   - Form submission workflow
   - Real-time updates work

5. **E2E Tests** (Cypress)
   - User flow: View dashboard → Click location → View details
   - User flow: Submit community report with images
   - User flow: View forecast for location
   - User flow: Filter and search on trends page
   - Mobile responsiveness tests

Setup:
- Configure Jest and React Testing Library
- Install and configure Cypress
- Create test utilities (mock data, render helpers)
- Add test scripts

Provide complete test implementation with examples.
```

---

### PHASE 7: Deployment & DevOps (Week 10-11)

**Objective:** Deploy application to production with CI/CD pipeline.

#### Step 7.1: Deployment Configuration

**Prompt for Claude:**
```
Create deployment configuration for the Bulacan Airshed System.

Deployment Strategy:

**Frontend:**
- Platform: Vercel (recommended) or Netlify
- Automatic deployments from GitHub
- Environment variables configuration
- Custom domain setup

**Backend:**
- Platform: Railway or Render
- PostgreSQL database hosting
- Environment variables
- Auto-deploy on push to main branch

**ML Service:**
- Platform: Railway or Render
- Python environment
- Model file storage

**Database:**
- Platform: Supabase (free tier) or Railway
- PostgreSQL with TimescaleDB extension
- Automated backups
- Connection pooling

Tasks:

1. **Create Deployment Scripts**
   - Build scripts for frontend
   - Build scripts for backend
   - Database migration scripts

2. **Environment Configuration**
   - Development (.env.development)
   - Staging (.env.staging)
   - Production (.env.production)
   - Document all environment variables

3. **Docker Configuration** (optional, for flexibility)
   - Dockerfile for backend
   - Dockerfile for ML service
   - docker-compose.yml for local development
   - Docker compose for production

4. **CI/CD Pipeline** (GitHub Actions)
   - Workflow for frontend deployment
   - Workflow for backend deployment
   - Run tests before deployment
   - Automated database migrations
   - Slack/email notifications on deployment

5. **Monitoring & Logging**
   - Set up error tracking (Sentry)
   - Application performance monitoring
   - Log aggregation
   - Uptime monitoring

6. **Backup Strategy**
   - Automated database backups (daily)
   - Backup retention policy (30 days)
   - Restore procedure documentation

Files to create:
- .github/workflows/deploy-frontend.yml
- .github/workflows/deploy-backend.yml
- Dockerfile (backend)
- Dockerfile (ml-service)
- docker-compose.yml
- deployment-guide.md

Provide complete deployment configuration and documentation.
```

---

### PHASE 8: Documentation (Week 11-12)

**Objective:** Create comprehensive documentation for thesis and future maintenance.

#### Step 8.1: Technical Documentation

**Prompt for Claude:**
```
Create comprehensive technical documentation for the Bulacan Airshed System.

Documents to create:

1. **System Architecture Document** (architecture.md)
   - High-level system overview diagram
   - Component interactions
   - Data flow diagrams
   - Technology stack explanation
   - Design decisions and rationale

2. **API Documentation** (api-documentation.md)
   - Complete endpoint reference
   - Request/response examples
   - Error codes and messages
   - Rate limiting information
   - Authentication (if added)
   - Postman collection export

3. **Database Schema Documentation** (database-schema.md)
   - Entity-Relationship Diagram (ERD)
   - Table descriptions
   - Relationships and constraints
   - Indexes and optimization
   - Migration guide

4. **ML Model Documentation** (ml-model-documentation.md)
   - Model selection rationale
   - Feature engineering process
   - Training methodology
   - Evaluation metrics and results
   - Prediction accuracy
   - Future improvement suggestions

5. **Setup and Installation Guide** (setup-guide.md)
   - Prerequisites
   - Step-by-step installation
   - Environment configuration
   - Database setup
   - Running locally
   - Troubleshooting common issues

6. **Deployment Guide** (deployment-guide.md)
   - Production deployment steps
   - Environment variables
   - Database migration
   - CI/CD pipeline setup
   - Monitoring configuration

7. **Developer Guide** (developer-guide.md)
   - Code structure explanation
   - Coding standards and conventions
   - Adding new features
   - Testing guidelines
   - Git workflow

8. **User Manual** (user-manual.md)
   - Feature overview
   - How to use each page
   - Screenshots and tutorials
   - FAQ
   - Contact information

9. **Thesis Documentation Requirements**
   - Abstract
   - Introduction and background
   - Related works and literature review
   - System design and methodology
   - Implementation details
   - Testing and results
   - Conclusions and recommendations
   - References and bibliography

Provide detailed outlines and templates for each document.
```

---

### PHASE 9: Testing, Bug Fixes & Optimization (Week 12)

**Objective:** Polish application and fix issues.

**Prompt for Claude:**
```
Guide me through final testing and optimization phase.

Tasks:

1. **Performance Optimization**
   - Analyze and optimize slow API endpoints
   - Implement caching strategies (Redis if needed)
   - Optimize database queries
   - Frontend bundle size optimization
   - Image optimization
   - Lazy loading components
   - Code splitting

2. **Cross-browser Testing**
   - Test on Chrome, Firefox, Safari, Edge
   - Test on mobile browsers (iOS Safari, Chrome Mobile)
   - Fix browser-specific issues
   - Ensure consistent experience

3. **Responsive Design Testing**
   - Test on various screen sizes:
     * Mobile (320px, 375px, 414px)
     * Tablet (768px, 1024px)
     * Desktop (1280px, 1440px, 1920px)
   - Fix layout issues
   - Ensure touch-friendly on mobile

4. **Accessibility Audit**
   - Run Lighthouse accessibility audit
   - Fix contrast issues
   - Add ARIA labels
   - Ensure keyboard navigation
   - Screen reader compatibility

5. **Security Review**
   - Input validation and sanitization
   - SQL injection prevention
   - XSS protection
   - CSRF protection
   - Rate limiting
   - Secure headers (Helmet.js)
   - Environment variable security

6. **Load Testing**
   - Simulate concurrent users
   - Test API under load
   - Test WebSocket connections
   - Identify bottlenecks
   - Optimize as needed

7. **User Acceptance Testing (UAT)**
   - Create UAT test cases
   - Have users test the system
   - Gather feedback
   - Fix critical issues

8. **Final Bug Fixes**
   - Fix all critical and high-priority bugs
   - Address medium and low priority if time allows
   - Re-test fixed issues

Provide checklist and testing procedures for each task.
```

---

## Additional Recommendations

### Suggested Development Timeline
- **Week 1-2:** Setup + Database Design
- **Week 2-4:** Backend API Development
- **Week 4-5:** ML Service Development
- **Week 5-8:** Frontend Development
- **Week 8-9:** External API Integration
- **Week 9-10:** Testing
- **Week 10-11:** Deployment
- **Week 11-12:** Documentation + Final Polish

### Best Practices Throughout Development

**Prompt for Claude at each phase:**
```
For [CURRENT PHASE], remind me of best practices:
1. Code quality standards (ESLint, Prettier)
2. Git commit message conventions
3. Code review checklist
4. Security considerations
5. Performance considerations
6. Documentation requirements
7. Testing requirements

Provide specific guidance for this phase.
```

### Team Collaboration
- Use GitHub Projects for task management
- Daily standups (even if virtual)
- Code reviews for all pull requests
- Shared documentation (Google Docs, Notion)
- Regular progress demos to advisor

### Common Pitfalls to Avoid
1. Not planning database schema properly
2. Hardcoding values instead of using environment variables
3. Ignoring error handling
4. Not testing edge cases
5. Poor commit messages
6. Not documenting code
7. Leaving console.logs in production
8. Not optimizing for mobile

---

## Quick Start Usage

To use this guide with Claude:

1. **Start with Phase 0**, copy the prompt and ask Claude to help
2. **Review the output**, ask follow-up questions if needed
3. **Implement the code** that Claude provides
4. **Test thoroughly** before moving to next step
5. **Document as you go** - don't leave it for the end
6. **Ask Claude for help** when stuck: "I'm getting error X in Phase Y, step Z. Here's my code: [paste code]. How do I fix this?"

---

## Emergency Fallback Prompts

If you encounter issues:

```
"Claude, I'm stuck on [SPECIFIC PROBLEM] in Phase [X]. 
Here's what I've tried: [DESCRIPTION]
Here's my code: [PASTE CODE]
Here's the error: [ERROR MESSAGE]
Please help me debug and fix this issue."
```

```
"Claude, I need to simplify Phase [X] because [REASON].
Can you provide a simpler alternative approach that still meets the requirements?"
```

```
"Claude, I'm behind schedule. I'm currently on Phase [X] and have [Y] weeks left.
Can you help me prioritize and create a revised plan focusing on MVP features?"
```

---

## Success Metrics

Your project will be successful when:

✅ Real-time dashboard displays air quality data for all 27 Bulacan locations
✅ Interactive map visualizes pollution with heatmap and markers
✅ ML model predicts air quality with reasonable accuracy (RMSE < 20)
✅ Community reports can be submitted and viewed
✅ Historical trends and analytics are visualized clearly
✅ System is responsive on mobile, tablet, and desktop
✅ External APIs (PAGASA/DENR) integrated successfully
✅ Comprehensive documentation completed
✅ Deployed and accessible online
✅ Thesis defense materials prepared

---

## Final Notes

- **Ask questions frequently** - Claude is here to help at every step
- **Don't rush** - Quality over speed, especially for database design
- **Test continuously** - Don't wait until the end
- **Version control** - Commit frequently with meaningful messages
- **Keep advisor updated** - Show progress regularly
- **Document decisions** - Write down why you chose certain approaches
- **Backup everything** - Code, database, documentation
- **Stay organized** - Use this guide as your roadmap

Good luck with your thesis! You're building something impactful for Bulacan's environment. 🌱

---

## Appendix: Useful Resources

**React & TypeScript:**
- React Documentation: https://react.dev
- TypeScript Documentation: https://www.typescriptlang.org/docs
- Tailwind CSS: https://tailwindcss.com/docs

**Backend:**
- Node.js Best Practices: https://github.com/goldbergyoni/nodebestpractices
- Express.js Guide: https://expressjs.com/en/guide/routing.html
- PostgreSQL Documentation: https://www.postgresql.org/docs

**Machine Learning:**
- scikit-learn Documentation: https://scikit-learn.org/stable
- FastAPI Documentation: https://fastapi.tiangolo.com

**Deployment:**
- Vercel Documentation: https://vercel.com/docs
- Railway Documentation: https://docs.railway.app

**Air Quality Standards:**
- WHO Air Quality Guidelines: https://www.who.int/news-room/fact-sheets/detail/ambient-(outdoor)-air-quality-and-health
- Philippine Clean Air Act: https://emb.gov.ph/clean-air-act/

**Libraries & Tools:**
- Leaflet.js: https://leafletjs.com
- Recharts: https://recharts.org
- Socket.io: https://socket.io/docs
- React Query: https://tanstack.com/query/latest