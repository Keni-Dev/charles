from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
from dotenv import load_dotenv
import os

# Load environment variables
load_dotenv()

app = FastAPI(
    title="Bulacan Airshed ML Service",
    description="Machine Learning API for air quality predictions",
    version="1.0.0"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify actual origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {
        "message": "Bulacan Airshed ML Service",
        "version": "1.0.0",
        "status": "active"
    }

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "model_path": os.getenv("MODEL_PATH", "./trained_models")
    }

@app.post("/predict")
async def predict(data: dict):
    """
    Predict air quality based on input features
    """
    # Placeholder for ML prediction logic
    return {
        "prediction": "Sample prediction",
        "confidence": 0.95,
        "features": data
    }

if __name__ == "__main__":
    port = int(os.getenv("API_PORT", 8000))
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=True)
