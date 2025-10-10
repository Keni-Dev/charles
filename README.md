# Bulacan Airshed Monitoring System

A comprehensive air quality monitoring system for Bulacan province, featuring real-time data collection, analysis, and predictive modeling.

## 🌟 Features

- **Real-time Monitoring**: Live air quality data from multiple monitoring stations
- **Interactive Dashboard**: Visualize air quality trends with charts and maps
- **Predictive Analytics**: ML-powered air quality predictions
- **Historical Analysis**: Analyze historical air quality patterns
- **Alert System**: Real-time notifications for air quality threshold breaches
- **Multi-pollutant Tracking**: Monitor PM2.5, PM10, CO, NO2, SO2, O3
- **User Authentication**: Secure access control and user management

## 🏗️ Architecture

```
├── frontend/          # React + TypeScript + Vite + Tailwind CSS
├── backend/           # Node.js + Express + TypeScript
├── ml-service/        # Python FastAPI + scikit-learn
├── database/          # PostgreSQL + TimescaleDB migrations
└── docker/            # Docker configuration files
```

## 🚀 Quick Start

### Prerequisites

- Node.js >= 18.x
- Python >= 3.11
- PostgreSQL >= 14 with TimescaleDB extension
- Docker & Docker Compose (optional)

### Option 1: Local Development

#### 1. Clone the repository
```bash
git clone <repository-url>
cd Charles
```

#### 2. Setup Frontend
```bash
cd frontend
npm install
cp .env.example .env
# Edit .env with your configuration
npm run dev
```

Frontend will be available at `http://localhost:5173`

#### 3. Setup Backend
```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your database credentials
npm run dev
```

Backend API will be available at `http://localhost:3000`

#### 4. Setup ML Service
```bash
cd ml-service
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

ML Service will be available at `http://localhost:8000`

#### 5. Setup Database
```bash
# Create database
createdb bulacan_airshed

# Enable TimescaleDB extension
psql -d bulacan_airshed -c "CREATE EXTENSION IF NOT EXISTS timescaledb;"

# Run migrations
cd database
# Run migration scripts in order
```

### Option 2: Docker Development

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

## 📁 Project Structure

```
Charles/
├── frontend/
│   ├── public/              # Static assets
│   ├── src/
│   │   ├── components/      # React components
│   │   ├── pages/          # Page components
│   │   ├── services/       # API service layer
│   │   ├── types/          # TypeScript type definitions
│   │   ├── utils/          # Utility functions
│   │   ├── App.tsx         # Main app component
│   │   └── main.tsx        # Entry point
│   ├── .env.example
│   ├── package.json
│   ├── tsconfig.json
│   ├── vite.config.ts
│   └── tailwind.config.js
│
├── backend/
│   ├── src/
│   │   ├── config/         # Configuration files
│   │   ├── controllers/    # Route controllers
│   │   ├── middleware/     # Express middleware
│   │   ├── models/         # Database models
│   │   ├── routes/         # API routes
│   │   ├── utils/          # Utility functions
│   │   └── index.ts        # Entry point
│   ├── .env.example
│   ├── package.json
│   └── tsconfig.json
│
├── ml-service/
│   ├── app/
│   │   ├── models/         # ML models
│   │   ├── utils/          # Utility functions
│   │   └── main.py         # FastAPI app
│   ├── trained_models/     # Saved ML models
│   ├── requirements.txt
│   └── .env.example
│
├── database/
│   ├── migrations/         # Database migrations
│   ├── seeds/              # Seed data
│   └── schema.sql          # Database schema
│
└── docker/
    ├── docker-compose.yml
    ├── Dockerfile.frontend
    ├── Dockerfile.backend
    └── Dockerfile.ml
```

## 🔧 Configuration

### Frontend (.env)
```env
VITE_API_URL=http://localhost:3000/api
VITE_WS_URL=http://localhost:3000
VITE_ML_API_URL=http://localhost:8000
```

### Backend (.env)
```env
PORT=3000
NODE_ENV=development
DB_HOST=localhost
DB_PORT=5432
DB_NAME=bulacan_airshed
DB_USER=postgres
DB_PASSWORD=your_password
JWT_SECRET=your_jwt_secret
JWT_EXPIRES_IN=7d
```

### ML Service (.env)
```env
MODEL_PATH=./trained_models
DB_URL=postgresql://user:password@localhost:5432/bulacan_airshed
API_PORT=8000
```

## 🧪 Testing

```bash
# Frontend tests
cd frontend
npm test

# Backend tests
cd backend
npm test

# ML Service tests
cd ml-service
pytest
```

## 📊 API Documentation

- Backend API: `http://localhost:3000/api-docs` (Swagger)
- ML Service API: `http://localhost:8000/docs` (FastAPI automatic docs)

## 🔒 Security

- JWT-based authentication
- Password hashing with bcrypt
- CORS protection
- Helmet.js security headers
- Input validation and sanitization
- SQL injection prevention with parameterized queries

## 📈 Monitoring Stack

- **Frontend**: React DevTools
- **Backend**: Morgan (HTTP logging), Winston (application logging)
- **Database**: PostgreSQL logs, TimescaleDB query optimization
- **ML Service**: FastAPI logging

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 Code Style

- **Frontend**: ESLint + Prettier (Airbnb style guide)
- **Backend**: ESLint + Prettier (Standard TypeScript)
- **ML Service**: Black + Pylint + mypy

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Team

Developed for the Bulacan Provincial Government

## 🆘 Support

For issues and questions:
- Create an issue in the repository
- Contact the development team

## 🗺️ Roadmap

- [ ] Advanced ML models (LSTM, Transformer)
- [ ] Multi-language support
- [ ] Public API for third-party integrations
- [ ] Integration with national air quality systems
- [ ] Satellite imagery integration
- [ ] Weather correlation analysis
