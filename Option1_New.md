# A.I.R. (An Intelligent Response) - Development Guide (Option 1: Modern Full-Stack)
## Smart Web Monitoring and Predictive Modeling System for Central Luzon's Airshed

## Project Overview
You are helping a BS Math Computer Science thesis team build **A.I.R. (An Intelligent Response)**, a comprehensive web-based air quality monitoring system for **Central Luzon (Region 3)**, Philippines. The system monitors, visualizes, and analyzes air quality data with real-time updates, predictive analytics using time series models and regression, and community engagement features.

## Tech Stack
- **Frontend:** React.js + TypeScript + Tailwind CSS
- **Backend:** Node.js + Express.js
- **Database:** PostgreSQL + TimescaleDB extension (for time-series data)
- **Real-time:** Socket.io for live updates
- **Maps:** Leaflet.js with OpenStreetMap
- **Charts:** Recharts
- **ML Service:** Python FastAPI microservice + Time Series Models (ARIMA/SARIMA) + Regression (Random Forest)
- **API Integration:** Axios for DENR-EMB Region 3 data
- **Deployment:** Frontend (Vercel/Netlify), Backend (Railway/Render), Database (Supabase/Railway)

## Geographic Scope - Central Luzon (Region 3)
**Provinces covered (7 provinces):**
1. **Aurora** - 8 municipalities, 1 component city
2. **Bataan** - 11 municipalities, 1 component city
3. **Bulacan** - 20 municipalities, 4 cities (Malolos, Meycauayan, San Jose del Monte, Baliwag)
4. **Nueva Ecija** - 27 municipalities, 5 cities
5. **Pampanga** - 19 municipalities, 2 cities
6. **Tarlac** - 17 municipalities, 1 city
7. **Zambales** - 13 municipalities, 1 city

**Total Coverage:** ~116 municipalities and cities across Central Luzon

**Initial Implementation:** Focus on key monitoring locations (capitals and major cities) - approximately 40-50 strategic locations, expandable to full coverage.

## Data Specifications
- **Update Frequency:** Every 30 minutes for real-time data (scalable to 15 min)
- **Historical Data:** Store 2 years minimum (expandable)
- **Initial Locations:** 40-50 strategic monitoring points (provincial capitals + major cities)
- **Pollutants Tracked:** PM2.5, PM10, CO₂, NO₂, SO₂, O₃
- **Weather Data:** Temperature, Humidity, Wind Speed, Wind Direction, Pressure
- **Data Source:** DENR-EMB Region 3 (primary), supplemented with simulated data for testing

## ML Models - Time Series & Regression
1. **Time Series Models:**
   - ARIMA (AutoRegressive Integrated Moving Average)
   - SARIMA (Seasonal ARIMA) - for seasonal patterns
   - Prophet (Facebook's time series forecasting) - alternative

2. **Regression Models:**
   - Random Forest Regressor
   - Gradient Boosting
   - Linear Regression (baseline)

3. **Hybrid Approach:**
   - Combine time series for temporal patterns
   - Use regression for weather correlation
   - Ensemble predictions for better accuracy

## Community Features (LGU-Focused)
- **LGU Community Reports:** Reports are geo-tagged and sent directly to concerned LGU agencies
- Image uploads (up to 3 images, max 5MB each)
- LGU admin moderation system
- GPS location tagging with municipality/province auto-detection
- Report categories: Smoke-belching vehicles, Open burning, Industrial emissions, Construction dust, Other
- Direct notification to relevant LGU environmental offices

---

## PHASE-BY-PHASE DEVELOPMENT GUIDE

### PHASE 0: Project Setup & Environment Configuration (Week 1)

**Objective:** Set up development environment, initialize repositories, and configure essential tools.

#### Step 0.1: Initialize Project Structure

**Prompt for Claude:**
```
Help me set up the initial project structure for A.I.R. (An Intelligent Response) - A Smart Web Monitoring and Predictive Modeling System for Central Luzon's Airshed.

Requirements:
- Frontend: React + TypeScript + Vite + Tailwind CSS
- Backend: Node.js + Express + TypeScript
- ML Service: Python FastAPI + Time Series Models (ARIMA, SARIMA, Prophet) + Regression Models
- Database: PostgreSQL with TimescaleDB

Project structure:
air-central-luzon/
├── frontend/              # React TypeScript app
├── backend/              # Node.js Express API
├── ml-service/           # Python FastAPI for predictions
│   ├── models/
│   │   ├── time_series/  # ARIMA, SARIMA, Prophet
│   │   └── regression/   # Random Forest, Gradient Boosting
│   └── hybrid/          # Ensemble predictions
├── docs/                 # Documentation
└── database/             # SQL scripts and migrations

Please provide:
1. Complete folder structure with all necessary directories
2. package.json for frontend with dependencies:
   - React, TypeScript, Vite, Tailwind CSS
   - Axios, Recharts, Leaflet, Socket.io-client
   - date-fns, react-router-dom
3. package.json for backend with dependencies:
   - Express, TypeScript, pg, socket.io, cors, dotenv
   - node-cron (for scheduled data syncs)
   - bcrypt, jsonwebtoken (for LGU admin auth)
4. requirements.txt for Python ML service:
   - FastAPI, uvicorn
   - statsmodels (ARIMA/SARIMA)
   - prophet (Facebook's time series)
   - scikit-learn (regression models)
   - pandas, numpy
   - joblib (model persistence)
   - psycopg2 (PostgreSQL connection)
5. .gitignore files for each directory
6. Basic README.md with setup instructions for Central Luzon scope
7. ESLint and Prettier configurations
8. Environment variable templates (.env.example) for:
   - DATABASE_URL
   - DENR_EMB_API_KEY (Region 3)
   - API endpoints for each service
```

---

### PHASE 1: Database Design & Setup (Week 1-2)

**Objective:** Create robust database schema for Central Luzon air quality data.

#### Step 1.1: Design Database Schema for Region 3

**Prompt for Claude:**
```
Design a comprehensive PostgreSQL database schema for the A.I.R. System covering Central Luzon (Region 3).

Requirements:
1. Create tables for:

**provinces**
- id (UUID, primary key)
- name (Aurora, Bataan, Bulacan, Nueva Ecija, Pampanga, Tarlac, Zambales)
- region (Central Luzon / Region 3)
- created_at, updated_at

**monitoring_locations**
- id (UUID, primary key)
- name (e.g., "Malolos City Hall", "Angeles City Center")
- province_id (FK to provinces)
- municipality (city/municipality name)
- barangay (optional)
- latitude, longitude
- type (ENUM: DENR_STATION, GOVERNMENT, COMMUNITY, MOBILE)
- status (ENUM: ACTIVE, INACTIVE, MAINTENANCE)
- installation_date
- created_at, updated_at

**air_quality_readings** (TimescaleDB hypertable)
- id (UUID)
- location_id (FK to monitoring_locations)
- timestamp (DateTime, indexed for time-series)
- pm25, pm10, co2, no2, so2, o3 (Float, nullable)
- source (ENUM: DENR_EMB_R3, SENSOR, SIMULATED, THIRD_PARTY)
- data_quality_score (Float, 0-1)
- created_at

**weather_data** (TimescaleDB hypertable)
- id (UUID)
- location_id (FK)
- timestamp (DateTime, indexed)
- temperature, humidity, wind_speed, wind_direction, pressure (Float)
- weather_condition (String)
- source (ENUM: PAGASA, OPENWEATHER)
- created_at

**aqi_calculations**
- id (UUID)
- location_id (FK)
- timestamp (DateTime, indexed)
- aqi_value (Integer)
- aqi_category (ENUM: GOOD, FAIR, UNHEALTHY, VERY_UNHEALTHY, ACUTELY_UNHEALTHY, EMERGENCY)
- dominant_pollutant (ENUM: PM25, PM10, CO2, NO2, SO2, O3)
- health_advisory (Text)
- created_at

**time_series_predictions**
- id (UUID)
- location_id (FK)
- prediction_timestamp (DateTime, indexed)
- predicted_aqi (Integer)
- predicted_category (String)
- model_type (ENUM: ARIMA, SARIMA, PROPHET)
- confidence_score (Float)
- seasonal_component (Float, nullable)
- trend_component (Float, nullable)
- created_at

**regression_predictions**
- id (UUID)
- location_id (FK)
- prediction_timestamp (DateTime, indexed)
- predicted_aqi (Integer)
- predicted_category (String)
- model_type (ENUM: RANDOM_FOREST, GRADIENT_BOOSTING, LINEAR)
- confidence_score (Float)
- feature_importance (JSONB - store feature weights)
- created_at

**ensemble_predictions** (Hybrid model results)
- id (UUID)
- location_id (FK)
- prediction_timestamp (DateTime, indexed)
- predicted_aqi (Integer)
- predicted_category (String)
- time_series_weight (Float)
- regression_weight (Float)
- final_confidence (Float)
- created_at

**lgu_users** (LGU admin accounts)
- id (UUID)
- username, email, password_hash
- full_name, position
- lgu_office (String - e.g., "Bulacan Provincial Environment Office")
- province_id (FK to provinces)
- municipality (optional - if municipal-level)
- role (ENUM: PROVINCIAL_ADMIN, MUNICIPAL_ADMIN, VIEWER)
- is_active (Boolean)
- created_at, updated_at

**community_reports**
- id (UUID)
- latitude, longitude
- province_id (FK)
- municipality, barangay
- report_type (ENUM: SMOKE_BELCHING, OPEN_BURNING, INDUSTRIAL, CONSTRUCTION, OTHER)
- description (Text)
- status (ENUM: PENDING, UNDER_REVIEW, APPROVED, REJECTED, RESOLVED)
- assigned_to_lgu (FK to lgu_users, nullable)
- lgu_response (Text, nullable)
- priority (ENUM: LOW, MEDIUM, HIGH, URGENT)
- reporter_contact (String, optional)
- created_at, updated_at, resolved_at

**report_images**
- id (UUID)
- report_id (FK to community_reports)
- image_url, storage_path
- uploaded_at

**data_sync_logs** (Track DENR-EMB syncs)
- id (UUID)
- sync_timestamp (DateTime)
- source (DENR_EMB_R3)
- records_fetched (Integer)
- records_inserted (Integer)
- records_updated (Integer)
- status (ENUM: SUCCESS, PARTIAL, FAILED)
- error_message (Text, nullable)
- created_at

2. Enable TimescaleDB extension for time-series optimization on:
   - air_quality_readings
   - weather_data

3. Create indexes for:
   - Location-based queries (lat/lng)
   - Time-series queries (timestamp ranges)
   - Province and municipality filters
   - Report status for LGU dashboard

4. Create database views:
   - latest_readings_per_location
   - daily_averages_by_province
   - monthly_trends_by_province
   - pending_lgu_reports

5. Insert seed data:
   - 7 provinces of Central Luzon
   - 40-50 strategic monitoring locations (capitals + major cities)
   - Sample historical data for testing

6. Create migration scripts using node-pg-migrate

Provide complete SQL files ready to execute, including TimescaleDB setup.
```

#### Step 1.2: Set Up Database Connection Layer

**Prompt for Claude:**
```
Create a database connection and query management layer for the A.I.R. backend system.

Requirements:
1. Set up pg (node-postgres) connection pool with TimescaleDB support
2. Create database utility functions with proper error handling
3. Create TypeScript interfaces matching the Central Luzon schema

4. Implement repository pattern with files:
   - ProvincesRepository.ts
   - LocationsRepository.ts (with province filtering)
   - AirQualityRepository.ts (time-series queries)
   - WeatherRepository.ts (time-series queries)
   - PredictionsRepository.ts (time series + regression + ensemble)
   - CommunityReportsRepository.ts (LGU-focused)
   - LGUUsersRepository.ts (admin management)
   - DataSyncRepository.ts (sync logs)

5. Each repository should include methods for:
   - Province-level aggregations
   - Municipality-level filtering
   - Time-series queries (hourly, daily, monthly)
   - Real-time latest data fetching

6. Create seed script to populate:
   - 7 provinces
   - Strategic monitoring locations across Region 3
   - Sample LGU admin users for each province

File structure:
backend/src/database/
  ├── connection.ts
  ├── repositories/
  │   ├── ProvincesRepository.ts
  │   ├── LocationsRepository.ts
  │   ├── AirQualityRepository.ts
  │   ├── PredictionsRepository.ts
  │   ├── CommunityReportsRepository.ts
  │   └── LGUUsersRepository.ts
  ├── types/
  │   └── database.types.ts
  └── seeds/
      ├── provinces.seed.ts
      ├── locations.seed.ts (Central Luzon locations)
      └── lgu-users.seed.ts

Provide complete implementation with TypeScript types.
```

---

### PHASE 2: Backend API Development (Week 2-4)

**Objective:** Build RESTful API endpoints for Central Luzon airshed data.

#### Step 2.1: Core Express Server Setup

**Prompt for Claude:**
```
Create the main Express.js server with TypeScript for the A.I.R. System API.

Requirements:
1. Express app with:
   - TypeScript configuration
   - CORS (allow frontend)
   - Body parser
   - Error handling middleware
   - Request logging (Morgan)
   - Rate limiting (protect DENR API calls)
   - Helmet for security
   - JWT authentication for LGU users

2. Folder structure:
   backend/src/
     ├── server.ts
     ├── app.ts
     ├── routes/
     │   ├── air-quality.routes.ts
     │   ├── predictions.routes.ts
     │   ├── reports.routes.ts
     │   ├── lgu.routes.ts
     │   ├── provinces.routes.ts
     │   └── auth.routes.ts
     ├── controllers/
     ├── services/
     ├── middleware/
     │   ├── auth.middleware.ts (JWT verification)
     │   ├── lgu-auth.middleware.ts
     │   └── rate-limit.middleware.ts
     ├── utils/
     └── types/

3. Environment configuration for:
   - Database connection
   - DENR-EMB Region 3 API credentials
   - JWT secret for LGU auth
   - Port and CORS origins

4. Health check endpoint: GET /api/health
5. API documentation endpoint (Swagger)

Provide production-ready Express setup with authentication.
```

#### Step 2.2: Air Quality Data Endpoints (Region 3)

**Prompt for Claude:**
```
Build comprehensive RESTful API endpoints for Central Luzon air quality data.

Endpoints:

**GET /api/air-quality/current**
- Return latest readings for all active locations in Region 3
- Support filtering by province: ?province=Bulacan
- Support filtering by municipality: ?municipality=Malolos
- Include AQI calculations
- Response: Array of location objects with current data

**GET /api/air-quality/province/:provinceId**
- Get aggregated air quality for entire province
- Calculate province-wide average AQI
- Show best and worst municipalities
- Include province statistics

**GET /api/air-quality/location/:locationId**
- Get detailed data for specific monitoring location
- Include 24-hour history
- Query params: startDate, endDate for custom range

**GET /api/air-quality/history**
- Historical data with pagination
- Query params: 
  * province, municipality, locationId
  * startDate, endDate
  * pollutant (PM25, PM10, etc.)
  * granularity (hourly, daily, monthly)
  * limit, offset

**GET /api/air-quality/statistics**
- Calculate statistics across Region 3
- Query params:
  * province (optional)
  * period (daily/weekly/monthly)
  * pollutant
- Return: averages, min, max, percentiles

**GET /api/air-quality/heatmap**
- Data formatted for map visualization
- All locations with current AQI and coordinates
- Filter by province if needed

**GET /api/air-quality/regional-overview**
- Overall Region 3 air quality summary
- Province-by-province breakdown
- Trend indicators
- Hotspot identification

**POST /api/air-quality/readings** (Admin/System only)
- Insert new readings (for testing or sensor integration)
- Validate data format and ranges
- Auto-calculate AQI

Requirements:
1. Controller-service-repository pattern
2. Input validation (express-validator)
3. Caching for frequently accessed data
4. Query optimization for TimescaleDB
5. TypeScript interfaces for all requests/responses
6. Swagger documentation

File structure:
backend/src/
  ├── routes/airQuality.routes.ts
  ├── controllers/airQuality.controller.ts
  ├── services/
  │   ├── airQuality.service.ts
  │   └── aqi.service.ts (calculation logic)
  └── validators/airQuality.validator.ts

Provide complete implementation with Province-aware filtering.
```

#### Step 2.3: LGU Community Reports Endpoints

**Prompt for Claude:**
```
Build API endpoints for LGU-focused community pollution reporting system.

Endpoints:

**POST /api/reports/submit**
- Accept report from public
- Auto-detect province and municipality from lat/lng
- Handle image uploads (multer, max 3 images)
- Validate inputs
- Auto-assign to relevant LGU based on location
- Send notification to assigned LGU admin
- Return report ID

**GET /api/reports**
- List reports with pagination
- Query params:
  * province, municipality
  * status (pending, under_review, approved, rejected, resolved)
  * type (smoke_belching, etc.)
  * assignedToLgu (for LGU dashboard)
  * priority
  * startDate, endDate
- Public access: show approved reports only
- LGU access: show all reports for their jurisdiction

**GET /api/reports/lgu/assigned** (LGU Auth required)
- Get reports assigned to logged-in LGU user
- Filter by status
- Sort by priority and date

**GET /api/reports/:reportId**
- Get single report details
- Public: approved reports only
- LGU: their assigned reports

**PATCH /api/reports/:reportId/status** (LGU Auth required)
- Update report status
- Add LGU response/notes
- Only for reports in their jurisdiction
- Log status changes

**PATCH /api/reports/:reportId/assign** (Provincial Admin only)
- Assign report to specific LGU user
- Change priority

**GET /api/reports/stats**
- Statistics for dashboard
- Public: general stats
- LGU: their jurisdiction stats
  * Total reports
  * By status, type, priority
  * Resolution time averages
  * Trends over time

**GET /api/reports/heatmap**
- Reports visualized on map
- Color-coded by status
- Filter by province/municipality

Requirements:
1. JWT authentication for LGU endpoints
2. Authorization checks (users can only manage their jurisdiction)
3. Image upload to cloud storage (Cloudinary)
4. Reverse geocoding to determine province/municipality
5. Email/SMS notifications to assigned LGU
6. Spam prevention (rate limiting)
7. Input sanitization (XSS protection)

File structure:
backend/src/
  ├── routes/reports.routes.ts
  ├── controllers/reports.controller.ts
  ├── services/
  │   ├── reports.service.ts
  │   ├── lgu-notification.service.ts
  │   └── geocoding.service.ts
  ├── middleware/
  │   ├── upload.middleware.ts
  │   └── jurisdiction-check.middleware.ts
  └── utils/imageStorage.utils.ts

Provide complete LGU-focused implementation.
```

#### Step 2.4: Predictions Endpoints (Time Series + Regression)

**Prompt for Claude:**
```
Create API endpoints for air quality predictions using time series and regression models.

Endpoints:

**GET /api/predictions/location/:locationId**
- Get predictions for specific location
- Query params:
  * model (time-series, regression, ensemble)
  * hours (3, 6, 24, 72)
- Return predictions from requested model type
- Include confidence scores

**GET /api/predictions/province/:provinceId**
- Get aggregated predictions for entire province
- Forecast for major cities in province
- Province-wide trend prediction

**GET /api/predictions/regional**
- Region 3 overview predictions
- Next 24-72 hours forecast
- Province-by-province breakdown

**POST /api/predictions/generate** (Admin only)
- Trigger prediction generation
- Specify location(s)
- Specify model types to use
- Queue background job

**GET /api/predictions/accuracy**
- Model performance metrics
- Compare time-series vs regression vs ensemble
- By location and time horizon
- Show MAE, RMSE, R² for each model

**GET /api/predictions/models/info**
- Information about ML models
- Time series: ARIMA, SARIMA, Prophet parameters
- Regression: Random Forest, Gradient Boosting parameters
- Last training date
- Accuracy metrics
- Feature importance (for regression)

Requirements:
1. Call Python ML service API
2. Cache predictions (30 min TTL)
3. Error handling for ML service downtime
4. Return ensemble (hybrid) predictions by default
5. TypeScript types for prediction responses
6. Compare multiple models in single response

File structure:
backend/src/
  ├── routes/predictions.routes.ts
  ├── controllers/predictions.controller.ts
  └── services/
      ├── predictions.service.ts
      ├── ml-client.service.ts (calls Python API)
      └── prediction-cache.service.ts

Provide complete implementation.
```

#### Step 2.5: LGU Authentication & Admin Endpoints

**Prompt for Claude:**
```
Implement LGU user authentication and admin management endpoints.

Endpoints:

**POST /api/auth/lgu/login**
- LGU user login
- Return JWT token
- Include user info and jurisdiction

**POST /api/auth/lgu/register** (Super Admin only)
- Create new LGU user account
- Assign province and municipality
- Assign role (provincial_admin, municipal_admin, viewer)

**GET /api/auth/lgu/me** (LGU Auth required)
- Get current user info
- Jurisdiction details

**POST /api/auth/lgu/logout**
- Invalidate JWT token

**GET /api/lgu/dashboard** (LGU Auth required)
- Dashboard data for LGU user
- Reports in their jurisdiction
- Air quality in their area
- Statistics and alerts

**GET /api/lgu/locations** (LGU Auth required)
- Monitoring locations in their jurisdiction
- Current status

**POST /api/lgu/data-export** (LGU Auth required)
- Export air quality data for their area
- CSV/Excel format
- Date range selection

Requirements:
1. JWT authentication with bcrypt password hashing
2. Role-based access control:
   - PROVINCIAL_ADMIN: Full access to province
   - MUNICIPAL_ADMIN: Access to their municipality only
   - VIEWER: Read-only access
3. Middleware to check jurisdiction
4. Secure password requirements
5. Session management

File structure:
backend/src/
  ├── routes/
  │   ├── auth.routes.ts
  │   └── lgu.routes.ts
  ├── controllers/
  │   ├── auth.controller.ts
  │   └── lgu.controller.ts
  ├── services/
  │   ├── auth.service.ts
  │   └── lgu.service.ts
  └── middleware/
      ├── auth.middleware.ts
      ├── lgu-role.middleware.ts
      └── jurisdiction.middleware.ts

Provide complete authentication system.
```

#### Step 2.6: WebSocket Real-Time Updates (Region-wide)

**Prompt for Claude:**
```
Implement WebSocket functionality for real-time air quality updates across Central Luzon.

Requirements:
1. Socket.io server integrated with Express

2. Event handlers:
   - 'connection' - Handle new connections
   - 'subscribe:province' - Subscribe to province updates
   - 'subscribe:municipality' - Subscribe to municipality
   - 'subscribe:location' - Subscribe to specific location
   - 'subscribe:region' - Subscribe to entire Region 3
   - 'unsubscribe:*' - Unsubscribe from channels
   - 'disconnect' - Handle disconnection

3. Server emits:
   - 'airQuality:update' - New reading (broadcast to relevant subscribers)
   - 'airQuality:provinceUpdate' - Province-wide update
   - 'aqi:alert' - Alert when threshold exceeded
   - 'report:new' - New community report (to LGU users)
   - 'prediction:update' - New predictions available

4. Room-based subscriptions:
   - Rooms by province: "province:Bulacan"
   - Rooms by municipality: "municipality:Malolos"
   - Rooms by location: "location:{uuid}"
   - Room for LGU users: "lgu:{lguUserId}"

5. Background job (node-cron):
   - Fetch new data every 30 minutes
   - Sync with DENR-EMB Region 3
   - Calculate AQI for new readings
   - Generate predictions
   - Broadcast updates to subscribers
   - Check alert conditions (send to subscribed users)

6. LGU-specific events:
   - Notify LGU users of new reports in their jurisdiction
   - Notify when AQI exceeds thresholds in their area
   - Authenticated events for admin actions

File structure:
backend/src/
  ├── websocket/
  │   ├── socket.ts
  │   ├── handlers/
  │   │   ├── airQuality.handler.ts
  │   │   ├── reports.handler.ts
  │   │   └── lgu.handler.ts
  │   └── jobs/
  │       ├── dataSyncRegion3.job.ts
  │       └── alertMonitor.job.ts

Provide complete WebSocket implementation with room management.
```

#### Step 2.7: DENR-EMB Region 3 API Integration

**Prompt for Claude:**
```
Implement integration with DENR-EMB Region 3 for official air quality data.

Requirements:

1. **DENR-EMB Region 3 Service** (backend/src/services/denr-r3.service.ts)

Functions:
- fetchAirQualityData(province, municipality) - Get readings
- fetchAllRegion3Data() - Get all Central Luzon data
- fetchHistoricalData(location, dateRange)
- parseDENRData(rawData) - Transform to our schema
- validateDataQuality() - Check for anomalies
- mapToLocations() - Map DENR stations to our locations

2. **Data Mapping**
   - Map DENR station IDs to our monitoring_locations
   - Transform pollutant units if needed
   - Handle missing data gracefully
   - Mark source as 'DENR_EMB_R3'

3. **Scheduled Sync Job** (backend/src/jobs/denrSync.job.ts)
   - Use node-cron to run every 30 minutes
   - Fetch data for all Region 3 locations
   - Update existing records or insert new
   - Calculate AQI from pollutant levels
   - Log sync status to data_sync_logs table
   - Trigger WebSocket broadcasts
   - Handle API failures with retry logic
   - Alert admin on repeated failures

4. **Data Validation**
   - Check for unrealistic values (outliers)
   - Flag missing data
   - Compare with previous readings
   - Calculate data quality score
   - Log validation issues

5. **Hybrid Approach**
   - Combine DENR official data with simulated data for locations without sensors
   - Clearly mark data source in database
   - Prioritize DENR data when available
   - Use interpolation for missing time periods

6. **Admin Endpoints**
   - GET /api/sync/status - View sync health
   - POST /api/sync/trigger - Manual sync
   - GET /api/sync/logs - Sync history
   - GET /api/sync/data-quality - Quality reports

File structure:
backend/src/
  ├── services/
  │   ├── denr-r3.service.ts
  │   └── dataValidator.service.ts
  ├── jobs/
  │   └── denrSync.job.ts
  ├── utils/
  │   ├── dataInterpolation.utils.ts
  │   └── outlierDetection.utils.ts
  └── middleware/
      └── dataSource.middleware.ts

Provide implementation with comprehensive error handling and data quality checks.
```

---

### PHASE 3: ML Prediction Service - Time Series & Regression (Week 4-6)

**Objective:** Build Python FastAPI microservice with multiple ML models.

#### Step 3.1: FastAPI Server Setup

**Prompt for Claude:**
```
Create Python FastAPI microservice for A.I.R. predictions with time series and regression models.

Requirements:
1. FastAPI application structure:
   ml-service/
     ├── main.py (FastAPI app)
     ├── models/
     │   ├── time_series/
     │   │   ├── arima_model.py
     │   │   ├── sarima_model.py
     │   │   └── prophet_model.py
     │   ├── regression/
     │   │   ├── random_forest.py
     │   │   ├── gradient_boosting.py
     │   │   └── linear_regression.py
     │   └── ensemble/
     │       └── hybrid_model.py
     ├── training/
     │   ├── train_time_series.py
     │   ├── train_regression.py
     │   └── train_ensemble.py
     ├── data/
     │   └── preprocessing.py
     ├── routes/
     │   ├── predictions.py
     │   ├── training.py
     │   └── evaluation.py
     ├── utils/
     │   ├── validators.py
     │   └── db_connection.py
     └── requirements.txt

2. Endpoints:
   - POST /predict/time-series - ARIMA/SARIMA/Prophet predictions
   - POST /predict/regression - Random Forest/GB predictions
   - POST /predict/ensemble - Hybrid model (best of both)
   - POST /train/time-series - Trigger time series model retraining
   - POST /train/regression - Trigger regression retraining
   - GET /models/info - All model metadata and accuracy
   - GET /models/compare - Compare model performance
   - GET /health - Health check

3. Dependencies in requirements.txt:
   - fastapi
   - uvicorn
   - statsmodels (ARIMA, SARIMA)
   - prophet (Facebook's time series)
   - scikit-learn (Random Forest, Gradient Boosting)
   - pandas, numpy
   - psycopg2 (connect to PostgreSQL)
   - joblib (model persistence)
   - pydantic (validation)

4. CORS for Node.js backend communication
5. Request validation with Pydantic models
6. Model versioning system
7. Automatic API docs with FastAPI

Provide complete FastAPI application with multiple model support.
```

#### Step 3.2: Data Preprocessing for Time Series & Regression

**Prompt for Claude:**
```
Build data preprocessing pipeline for both time series and regression models.

File: ml-service/data/preprocessing.py

Requirements:

1. **Fetch Data from PostgreSQL**
   - Connect to Supabase/Railway PostgreSQL
   - Fetch air quality readings (time-series data)
   - Fetch weather data
   - Join on location and timestamp
   - Filter by date range (last 2 years for training)

2. **Time Series Preprocessing**
   - Handle missing values:
     * Forward fill for short gaps (< 2 hours)
     * Interpolation for medium gaps
     * Drop if too many consecutive missing values
   - Ensure regular time intervals (resample to 30-min or hourly)
   - Check for stationarity (Augmented Dickey-Fuller test)
   - Difference data if non-stationary
   - Detect and handle outliers (Z-score method)
   - Split: Train (80%), Test (20%) - temporal ordering preserved

3. **Regression Feature Engineering**
   - Target: Future AQI (t+3h, t+6h, t+24h, t+72h)
   - Features:
     * Lag features: AQI at t-1h, t-3h, t-6h, t-12h, t-24h
     * Pollutant lags: PM2.5, PM10, etc. at previous timestamps
     * Rolling averages: 3h, 6h, 12h, 24h windows
     * Rolling std dev: capture volatility
     * Weather features: temp, humidity, wind_speed, wind_direction, pressure
     * Temporal features: hour_of_day, day_of_week, month, season
     * Province/municipality indicators (one-hot encoding)
     * Interaction features: temp * humidity, wind_speed * direction
     * Trend features: 7-day moving average, 30-day moving average

4. **Feature Scaling**
   - StandardScaler for numerical features
   - Save scaler for deployment
   - Keep temporal order in train/test split

5. **Seasonal Decomposition** (for SARIMA)
   - Extract trend, seasonal, and residual components
   - Determine seasonal period (daily: 48 if 30-min intervals, weekly: 336)
   - Use for SARIMA model configuration

6. **Data Quality Checks**
   - Check for sufficient data (minimum 6 months)
   - Identify gaps in time series
   - Calculate completeness percentage
   - Flag locations with poor data quality
   - Generate data quality report

7. **Save Preprocessed Data**
   - Time series: CSV with regular intervals
   - Regression: Parquet files with features
   - Metadata: JSON with preprocessing params
   - Separate files per location or aggregated

Classes/Functions:
- TimeSeriesPreprocessor
- RegressionPreprocessor
- DataQualityChecker
- FeatureEngineer
- SeasonalDecomposer

Provide complete preprocessing pipeline with both approaches.
```

#### Step 3.3: Time Series Models (ARIMA, SARIMA, Prophet)

**Prompt for Claude:**
```
Implement time series forecasting models for air quality prediction.

**A. ARIMA Model** (ml-service/models/time_series/arima_model.py)

Requirements:
1. Use statsmodels ARIMA
2. Auto-select best parameters using AIC/BIC:
   - p (autoregressive order): try 0-5
   - d (differencing order): 0-2
   - q (moving average order): 0-5
3. Grid search or auto_arima for optimal (p,d,q)
4. Train separate models for different horizons:
   - 3-hour ahead
   - 6-hour ahead
   - 24-hour ahead
   - 72-hour ahead
5. Evaluate with:
   - MAE (Mean Absolute Error)
   - RMSE (Root Mean Squared Error)
   - MAPE (Mean Absolute Percentage Error)
6. Save model with joblib
7. Generate prediction intervals (confidence bounds)

**B. SARIMA Model** (ml-service/models/time_series/sarima_model.py)

Requirements:
1. Use statsmodels SARIMAX
2. Parameters: (p,d,q)(P,D,Q,s)
   - Non-seasonal: (p,d,q) same as ARIMA
   - Seasonal: (P,D,Q,s)
     * P: seasonal AR order (0-2)
     * D: seasonal differencing (0-1)
     * Q: seasonal MA order (0-2)
     * s: seasonal period (48 for daily with 30-min data, 336 for weekly)
3. Auto-select using grid search
4. Better for data with clear seasonal patterns
5. Train for each prediction horizon
6. Evaluate and compare with ARIMA

**C. Prophet Model** (ml-service/models/time_series/prophet_model.py)

Requirements:
1. Use Facebook Prophet
2. Configure:
   - Daily seasonality
   - Weekly seasonality
   - Yearly seasonality
   - Holiday effects (Philippine holidays)
3. Add regressors:
   - Weather variables (temperature, humidity, wind)
   - Province indicators
4. Handles missing data automatically
5. Provides uncertainty intervals
6. Often more robust than ARIMA/SARIMA

**Training Script** (ml-service/training/train_time_series.py)

Process:
1. Load preprocessed data
2. For each location:
   - Train ARIMA model
   - Train SARIMA model
   - Train Prophet model
3. Compare performance metrics
4. Select best model per location
5. Save all models with metadata:
   - Model type
   - Parameters
   - Training date
   - Accuracy metrics
   - Data quality score
6. Generate training report

Evaluation metrics to track:
- MAE, RMSE, MAPE
- Prediction interval coverage
- By prediction horizon (3h, 6h, 24h, 72h)
- By location/province

Provide complete implementation of all three time series models with training pipeline.
```

#### Step 3.4: Regression Models (Random Forest, Gradient Boosting)

**Prompt for Claude:**
```
Implement regression models for air quality prediction with weather correlation.

**A. Random Forest Regressor** (ml-service/models/regression/random_forest.py)

Requirements:
1. Use scikit-learn RandomForestRegressor
2. Hyperparameter tuning with GridSearchCV or RandomizedSearchCV:
   - n_estimators: [100, 200, 300, 500]
   - max_depth: [10, 20, 30, None]
   - min_samples_split: [2, 5, 10]
   - min_samples_leaf: [1, 2, 4]
   - max_features: ['sqrt', 'log2', None]
3. Train separate models for each horizon:
   - 3-hour, 6-hour, 24-hour, 72-hour
4. Feature importance analysis
5. Cross-validation (5-fold time-series split)
6. Evaluate: MAE, RMSE, R², MAPE

**B. Gradient Boosting** (ml-service/models/regression/gradient_boosting.py)

Requirements:
1. Use scikit-learn GradientBoostingRegressor or XGBoost
2. Hyperparameters:
   - n_estimators: [100, 200, 300]
   - learning_rate: [0.01, 0.05, 0.1, 0.2]
   - max_depth: [3, 5, 7]
   - subsample: [0.8, 0.9, 1.0]
3. Often more accurate than Random Forest
4. Train for each horizon
5. Feature importance
6. Early stopping to prevent overfitting

**C. Linear Regression Baseline** (ml-service/models/regression/linear_regression.py)

Requirements:
1. Simple linear regression with polynomial features
2. Use as baseline for comparison
3. Ridge or Lasso regularization
4. Fast training, interpretable

**Training Script** (ml-service/training/train_regression.py)

Process:
1. Load preprocessed features
2. For each prediction horizon:
   - Train Random Forest
   - Train Gradient Boosting
   - Train Linear Regression baseline
3. Compare models
4. Select best model per horizon
5. Save models and scalers
6. Generate feature importance plots
7. Create training report

Features to track importance:
- Which pollutants are most predictive?
- Weather impact (temperature, humidity, wind)
- Temporal patterns (hour, day, month)
- Geographic factors (province, municipality)

Evaluation:
- Test set performance
- Cross-validation scores
- Prediction vs actual plots
- Residual analysis
- Feature importance rankings

Provide complete implementation of regression models with training pipeline.
```

#### Step 3.5: Ensemble (Hybrid) Model

**Prompt for Claude:**
```
Create ensemble model that combines time series and regression predictions.

File: ml-service/models/ensemble/hybrid_model.py

Approach:

1. **Ensemble Strategy**
   - Get predictions from best time series model (ARIMA/SARIMA/Prophet)
   - Get predictions from best regression model (RF/GB)
   - Combine using weighted average:
     * Time series weight (w_ts)
     * Regression weight (w_reg)
     * Final prediction = w_ts * pred_ts + w_reg * pred_reg
   
2. **Weight Optimization**
   - Use validation set to find optimal weights
   - Try different weight combinations: (0.7, 0.3), (0.6, 0.4), (0.5, 0.5), etc.
   - Select weights that minimize validation error
   - Weights may differ by:
     * Prediction horizon (time series better for short-term, regression for long-term)
     * Location (data quality affects model performance)
     * Season (seasonal patterns favor time series)

3. **Adaptive Weighting**
   - Adjust weights based on recent model performance
   - If time series has been more accurate recently, increase w_ts
   - Use rolling window evaluation (last 7 days)

4. **Confidence Scoring**
   - Calculate ensemble confidence based on:
     * Agreement between models (higher confidence if both similar)
     * Individual model confidence scores
     * Historical accuracy
   - Return confidence with prediction

5. **Fallback Logic**
   - If one model fails, use the other
   - If both fail, use historical average

Training Script: ml-service/training/train_ensemble.py

Process:
1. Load trained time series models
2. Load trained regression models
3. Generate predictions on validation set
4. Optimize ensemble weights
5. Evaluate ensemble performance
6. Compare with individual models
7. Save ensemble configuration

Evaluation:
- MAE, RMSE, R², MAPE for ensemble
- Compare with individual models
- Show when ensemble outperforms
- Analyze failure cases

Provide complete ensemble implementation with adaptive weighting.
```

#### Step 3.6: Prediction API Implementation

**Prompt for Claude:**
```
Implement prediction endpoints in FastAPI service.

File: ml-service/routes/predictions.py

Endpoints:

**POST /predict/time-series**
Input:
{
  "location_id": "uuid",
  "model_type": "arima" | "sarima" | "prophet" | "best",
  "forecast_hours": [3, 6, 24, 72]
}

Process:
1. Fetch latest data for location from database
2. Preprocess for time series
3. Load specified model (or best performing)
4. Generate predictions
5. Calculate confidence intervals
6. Return predictions

**POST /predict/regression**
Input:
{
  "location_id": "uuid",
  "model_type": "random_forest" | "gradient_boosting" | "best",
  "forecast_hours": [3, 6, 24, 72],
  "weather_forecast": {...} (optional)
}

Process:
1. Fetch latest data
2. Engineer features
3. If weather forecast provided, use it; otherwise use persistence model
4. Load model
5. Generate predictions
6. Return with feature importance

**POST /predict/ensemble**
Input:
{
  "location_id": "uuid",
  "forecast_hours": [3, 6, 24, 72],
  "weather_forecast": {...} (optional)
}

Process:
1. Generate time series prediction
2. Generate regression prediction
3. Combine using ensemble weights
4. Calculate ensemble confidence
5. Return hybrid prediction

**POST /predict/batch**
- Predict for multiple locations at once
- Efficient for regional predictions
- Return array of predictions

Output format:
{
  "location_id": "uuid",
  "predictions": [
    {
      "timestamp": "ISO datetime",
      "predicted_aqi": 85,
      "predicted_category": "FAIR",
      "confidence_score": 0.87,
      "model_type": "ensemble",
      "upper_bound": 95,
      "lower_bound": 75,
      "dominant_pollutant": "PM25"
    }
  ],
  "model_info": {
    "time_series_model": "sarima",
    "regression_model": "gradient_boosting",
    "ensemble_weights": {"time_series": 0.6, "regression": 0.4},
    "trained_on": "datetime",
    "accuracy_metrics": {...}
  }
}

Requirements:
- Input validation with Pydantic
- Error handling for missing data
- Caching predictions (15-30 min)
- Logging all requests
- Rate limiting
- Async processing for batch requests

Provide complete prediction API with all endpoints.
```

---

### PHASE 4: Frontend Development (Week 6-10)

**Objective:** Build React frontend for Central Luzon airshed visualization.

#### Step 4.1: Frontend Setup & Routing

**Prompt for Claude:**
```
Set up React + TypeScript frontend with routing for A.I.R. System.

Requirements:
1. Vite + React + TypeScript + Tailwind CSS
2. Dependencies:
   - React Router v6
   - Axios
   - Socket.io-client
   - React Query (TanStack Query)
   - Zustand (state management)
   - Leaflet, Recharts
   - date-fns
   - react-hook-form + zod

3. Routing structure:
   - / (Home - Regional Dashboard)
   - /province/:provinceId (Province Overview)
   - /map (Interactive Map - Region 3)
   - /locations (All Locations List)
   - /location/:id (Detailed Location View)
   - /forecast (Regional Forecast)
   - /forecast/province/:provinceId (Province Forecast)
   - /reports (Community Reports)
   - /reports/new (Submit Report)
   - /reports/:id (Report Detail)
   - /trends (Historical Trends & Analytics)
   - /trends/province/:provinceId (Province Trends)
   - /about (About A.I.R.)
   - /lgu/login (LGU Login)
   - /lgu/dashboard (LGU Dashboard - Protected)

4. Layout:
   - Responsive header with navigation
   - Province selector dropdown (quick navigate)
   - Footer with DENR-EMB R3 attribution
   - Mobile hamburger menu
   - Breadcrumb navigation

5. Environment config:
   - API URLs (backend, ML service)
   - Mapbox token
   - WebSocket URL

File structure:
frontend/src/
  ├── main.tsx
  ├── App.tsx
  ├── routes/
  ├── pages/
  │   ├── dashboard/
  │   ├── province/
  │   ├── map/
  │   ├── location/
  │   ├── forecast/
  │   ├── reports/
  │   ├── trends/
  │   └── lgu/
  ├── components/
  │   ├── layout/
  │   ├── ui/
  │   ├── features/
  │   └── province/
  ├── services/
  ├── hooks/
  ├── store/
  ├── types/
  └── utils/

Provide complete setup with routing for Central Luzon scope.
```

#### Step 4.2: Regional Dashboard (Region 3 Overview)

**Prompt for Claude:**
```
Build main dashboard showing Central Luzon (Region 3) air quality overview.

Page: frontend/src/pages/dashboard/RegionalDashboard.tsx

Sections:

1. **Hero Section**
   - Title: "Central Luzon Air Quality Monitor"
   - Overall Region 3 AQI (weighted average)
   - Large color-coded display
   - Health advisory for the region
   - Last updated timestamp

2. **Province Cards Grid**
   - Display all 7 provinces as large cards:
     * Aurora, Bataan, Bulacan, Nueva Ecija, Pampanga, Tarlac, Zambales
   - Each card shows:
     * Province name
     * Average AQI (from all locations in province)
     * Color-coded badge
     * Number of monitoring locations
     * Trend indicator (improving/worsening from yesterday)
     * Number of unhealthy locations (if any)
     * "View Details" button → navigate to province page
   - Grid: 1 col mobile, 2 tablet, 3-4 desktop
   - Real-time updates via WebSocket

3. **Regional Statistics**
   - Total monitoring locations active
   - Provinces with good air quality (AQI ≤ 50)
   - Provinces with unhealthy air quality (AQI > 100)
   - Most polluted province (current)
   - Cleanest province (current)
   - Regional average by pollutant (PM2.5, PM10, etc.)

4. **Regional Alert Banner**
   - Show if any province has unhealthy air
   - List affected provinces
   - Quick links to those provinces
   - Dismissible

5. **Quick Actions**
   - "View Regional Map" button
   - "View Regional Forecast" button
   - "Submit Community Report" button
   - "View Historical Trends" button

6. **Recent Regional Activity**
   - Latest community reports (recent 5)
   - Latest air quality updates
   - System announcements

7. **Regional Trends Mini Chart**
   - Line chart showing Region 3 average AQI over last 7 days
   - Small preview, click to expand

Components:
- <RegionalHero />
- <ProvinceCard />
- <RegionalStats />
- <AlertBanner />
- <QuickActions />
- <RecentActivity />
- <MiniTrendChart />

Requirements:
- Real-time data updates (WebSocket)
- Loading skeletons
- Error handling
- Mobile responsive
- Smooth animations
- Click province card → navigate to province page

Provide complete regional dashboard implementation.
```

#### Step 4.3: Province Overview Page

**Prompt for Claude:**
```
Create detailed province overview page showing all locations within a province.

Page: frontend/src/pages/province/ProvinceOverview.tsx
Route: /province/:provinceId

Sections:

1. **Province Header**
   - Province name (e.g., "Bulacan Province")
   - Breadcrumb: Home > Provinces > Bulacan
   - Overall province AQI (average of all locations)
   - Large color-coded display
   - Province health advisory
   - Share button

2. **Province Statistics Cards**
   - Total monitoring locations in province
   - Average AQI
   - Best location (lowest AQI)
   - Worst location (highest AQI)
   - Locations with unhealthy air
   - Trend vs yesterday

3. **Municipality/City Tabs or Filter**
   - Dropdown or tabs to filter by municipality
   - "All Locations" default view
   - Show locations grouped by municipality

4. **Location Cards Grid**
   - Display all monitoring locations in province
   - Each card:
     * Location name (e.g., "Malolos City Hall")
     * Municipality/City
     * Current AQI with badge
     * Main pollutant level
     * Trend indicator
     * Last updated
     * Click to view details
   - Grid layout responsive
   - Real-time updates

5. **Province Map**
   - Map showing only this province
   - All monitoring locations marked
   - Color-coded markers
   - Province boundary highlighted
   - Click marker for popup

6. **24-Hour Province Trend**
   - Line chart: province average AQI over 24h
   - Show best and worst locations as separate lines
   - Color zones (good, fair, unhealthy)

7. **Province Forecast Preview**
   - Next 24-72 hours prediction
   - Link to full forecast page

8. **Community Reports in Province**
   - Recent reports within province
   - Count by municipality
   - Link to full reports page filtered by province

9. **Weather Overview**
   - General weather conditions across province
   - Average temp, humidity, wind

Requirements:
- Dynamic route parameter (:provinceId)
- Fetch data for specific province
- Real-time updates
- Filter by municipality
- Navigate to location details
- Mobile responsive
- Loading states
- Error handling

Components:
- <ProvinceHeader />
- <ProvinceStats />
- <MunicipalityFilter />
- <LocationCard />
- <ProvinceMap />
- <ProvinceTrendChart />
- <ForecastPreview />

Provide complete province overview page.
```

#### Step 4.4: Interactive Regional Map (Central Luzon)

**Prompt for Claude:**
```
Build interactive map showing all Central Luzon monitoring locations.

Page: frontend/src/pages/map/RegionalMap.tsx

Requirements:

1. **Map Setup**
   - Leaflet.js or Mapbox GL JS
   - Center on Central Luzon (approx. 15.4°N, 120.8°E)
   - Zoom to show entire Region 3
   - Province boundaries overlaid (GeoJSON)
   - OpenStreetMap or Mapbox tiles

2. **Data Layers**
   - **Heatmap Layer:**
     * Show pollution intensity across region
     * Color gradient: green → yellow → orange → red → purple
     * Toggle on/off
   - **Marker Layer:**
     * Custom markers for each monitoring location
     * Color-coded by current AQI
     * Marker clustering when zoomed out
     * Pulse animation for unhealthy locations (AQI > 100)
   - **Province Boundaries:**
     * Outline of each province
     * Hover to highlight
     * Click to filter to that province
   - **Municipality Boundaries:** (optional)
     * Show when zoomed in

3. **Custom Markers**
   - Color by AQI category
   - Size indicates importance (capital cities larger)
   - Click to show popup:
     * Location name
     * Municipality, Province
     * Current AQI and category
     * Pollutant breakdown (mini table)
     * Mini 24h trend chart
     * "View Full Details" button

4. **Map Controls Sidebar**
   - **Province Filter:**
     * Dropdown to select province
     * "All Provinces" default
     * Zoom to selected province
   - **Municipality Filter:**
     * Active when province selected
   - **Layer Toggles:**
     * Heatmap on/off
     * Markers on/off
     * Province boundaries on/off
   - **AQI Level Filters:**
     * Checkboxes: Good, Fair, Unhealthy, Very Unhealthy, Hazardous
     * Show only locations matching filter
   - **Pollutant Filter:**
     * Filter by dominant pollutant
   - **Legend:**
     * Color meanings
     * AQI categories
   - **Export Map:**
     * Save as image button

5. **Real-Time Updates**
   - Update markers when new data arrives (WebSocket)
   - Smooth transitions (animate marker color changes)
   - Update heatmap
   - Show "Updated" notification

6. **Mobile Optimization**
   - Collapsible sidebar (slide from left)
   - Touch gestures (pinch to zoom)
   - Bottom sheet for location details
   - Responsive controls

7. **Search Functionality**
   - Search bar for location/municipality/province
   - Autocomplete suggestions
   - Zoom to searched location

Components:
- <MapContainer />
- <MapSidebar />
- <HeatmapLayer />
- <LocationMarker />
- <ProvinceOverlay />
- <LocationPopup />
- <MapLegend />
- <MapSearch />

File: components/map/ folder

Provide complete regional map implementation with all features.
```

#### Step 4.5: Location Detail Page (same as before, but with province context)

**Prompt for Claude:**
```
Create detailed location view showing comprehensive data for a single monitoring station.

Page: frontend/src/pages/location/LocationDetail.tsx
Route: /location/:id

(Similar to Option 1 Phase 4.4, but with province/municipality context)

Additional elements:
- Breadcrumb: Home > [Province] > [Municipality] > [Location Name]
- Province and municipality clearly displayed
- Link back to province overview
- Show provincial average for comparison
- Highlight if this location is best/worst in province
- Show nearby locations (same province)
- Community reports in this municipality

Use same structure as Option 1 Phase 4.4 but add provincial context throughout.

Provide complete implementation with regional awareness.
```

#### Step 4.6: Regional & Provincial Forecast Pages

**Prompt for Claude:**
```
Build forecast pages for regional and provincial air quality predictions.

**A. Regional Forecast Page**
File: frontend/src/pages/forecast/RegionalForecast.tsx
Route: /forecast

Features:
1. **Region 3 Overview Forecast**
   - Timeline: 3h, 6h, 24h, 72h ahead
   - Regional average predicted AQI
   - Color-coded timeline

2. **Province Forecast Grid**
   - Forecast card for each of 7 provinces
   - Next 24-72 hours prediction
   - Click to view detailed province forecast

3. **Model Information**
   - Explain time series + regression ensemble
   - Show accuracy metrics
   - Model performance by province

4. **Forecast Comparison**
   - Select up to 4 provinces
   - Side-by-side forecast charts
   - Compare trends

5. **Alert Predictions**
   - Highlight provinces expecting unhealthy air
   - Specific time periods of concern

**B. Provincial Forecast Page**
File: frontend/src/pages/forecast/ProvinceForecast.tsx
Route: /forecast/province/:provinceId

Features:
1. **Province Header**
   - Province name
   - Breadcrumb navigation

2. **Provincial Forecast Timeline**
   - Detailed 72-hour forecast
   - Hourly breakdown
   - Confidence intervals shown

3. **Location-Specific Forecasts**
   - Forecast for each monitoring location in province
   - Identify which locations will have worst air quality
   - Timeline for each

4. **Influencing Factors**
   - Weather forecast impact (temp, humidity, wind)
   - Historical patterns for this province
   - Seasonal considerations
   - Day-of-week patterns

5. **Model Comparison**
   - Show time series vs regression predictions
   - Ensemble result
   - Which model is more confident

6. **Recommended Actions**
   - Health advisories for predicted conditions
   - Suggested precautions
   - Best times for outdoor activities

7. **Export Options**
   - Download forecast as PDF
   - Export data CSV
   - Share forecast link

Components:
- <RegionalForecastOverview />
- <ProvinceForecastCard />
- <ForecastTimeline />
- <ModelComparison />
- <InfluencingFactors />
- <ForecastChart /> (Recharts)
- <AlertPredictions />

Provide complete forecast pages with time series + regression model integration.
```

#### Step 4.7: LGU-Focused Community Reports

**Prompt for Claude:**
```
Create community reports section with LGU integration.

**A. Public Reports List Page**
File: frontend/src/pages/reports/ReportsList.tsx
Route: /reports

Features:
1. **Filters**
   - Province dropdown
   - Municipality dropdown (filtered by province)
   - Report type
   - Status (show only approved for public)
   - Date range
   - Sort options

2. **Reports Grid**
   - Each report card:
     * Report type icon
     * Location (Municipality, Province)
     * Description excerpt
     * Image thumbnails
     * Status badge (approved/resolved)
     * Timestamp
     * View details button
   - Grid layout responsive
   - Pagination

3. **Statistics Dashboard**
   - Total reports by province (bar chart)
   - Reports by type (pie chart)
   - Resolution rate
   - Trend over time

4. **Map View**
   - Toggle to map view
   - Show approved reports as markers
   - Color-coded by type
   - Click for details

**B. Submit Report Page**
File: frontend/src/pages/reports/SubmitReport.tsx
Route: /reports/new

Form:
1. **Location Selection**
   - Interactive map (drop pin)
   - Or "Use My Location" button
   - Auto-detect province and municipality from coordinates
   - Manual address input as fallback
   - Display: "This report will be sent to [Municipality/Province] LGU"

2. **Report Type**
   - Radio buttons with icons:
     * Smoke-belching vehicle
     * Open burning (waste, leaves)
     * Industrial emissions
     * Construction dust
     * Other (specify)

3. **Description**
   - Textarea (max 500 chars)
   - Character counter
   - Prompt: "Describe what you observed, when, and any other details..."

4. **Photo Upload**
   - Drag-drop or click
   - Up to 3 images (5MB each)
   - Preview thumbnails
   - Image compression
   - Delete option

5. **Contact Info** (Optional)
   - Name, email, or phone
   - "For follow-up purposes only"
   - Privacy notice: "Your contact will only be shared with the assigned LGU"

6. **Submit**
   - Validation (location, type, description required)
   - Loading state
   - Success message: "Your report #[ID] has been submitted to [LGU Name]. You can track its status using this ID."
   - Option to view report

**C. Report Detail Page**
File: frontend/src/pages/reports/ReportDetail.tsx
Route: /reports/:id

Content:
- Full report information
- Image gallery (lightbox)
- Location on map with province/municipality context
- Status timeline:
  * Submitted
  * Under Review (if LGU opened it)
  * Approved / Rejected
  * Resolved (if addressed)
- LGU response/notes (if public)
- Assigned LGU office name
- Similar reports nearby (same municipality)

**D. LGU Dashboard** (Protected Route)
File: frontend/src/pages/lgu/LGUDashboard.tsx
Route: /lgu/dashboard

Features (for logged-in LGU users):
1. **My Jurisdiction Overview**
   - Air quality in their province/municipality
   - Current AQI
   - Trend
   - Locations in their area

2. **Assigned Reports**
   - Reports in their jurisdiction
   - Filter by status, priority, type
   - Assign priority
   - Update status
   - Add response notes
   - Mark as resolved

3. **Reports Statistics**
   - Total pending, under review, resolved
   - Average resolution time
   - Reports by type
   - Trend over time

4. **Quick Actions**
   - View air quality in jurisdiction
   - View all reports
   - Download data for jurisdiction
   - Generate reports (PDF/CSV)

5. **Notifications**
   - New reports in jurisdiction
   - High priority reports
   - Unhealthy air quality alerts

**E. LGU Login Page**
File: frontend/src/pages/lgu/Login