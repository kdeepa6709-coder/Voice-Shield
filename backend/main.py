import os
import shutil
import joblib
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware

# Import your helper functions from your other files
from backend.audio.preprocessing import extract_features
from backend.risk_engine import assess_risk

app = FastAPI(title="Voice-Shield API")

# Allow your Flutter app to communicate with this backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load the trained deepfake detection model
MODEL_PATH = "backend/deepfake_model.pkl"
model = joblib.load(MODEL_PATH) if os.path.exists(MODEL_PATH) else None


@app.post("/analyze")
async def analyze_audio(file: UploadFile = File(...)):
    if model is None:
        raise HTTPException(
            status_code=500,
            detail="Model file not found. Run ml/dataset/train.py first to generate backend/deepfake_model.pkl."
        )

    # 1. Save the uploaded audio temporarily
    temp_file_path = f"temp_{file.filename}"
    try:
        with open(temp_file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # 2. Extract features using preprocessing.py
        features = extract_features(temp_file_path)

        # 3. Predict the probability of being fake (class 1 = fake)
        fake_probability = float(model.predict_proba([features])[0][1])

        # 4. Pass the score to assess_risk()
        # Note: Passing True as a placeholder for speaker verification until Week 4 is connected
        risk_result = assess_risk(fake_probability, is_speaker_verified=True)

        # 5. Return the JSON result to your Flutter app
        return {
            "filename": file.filename,
            "fake_probability": round(fake_probability, 4),
            "risk_level": risk_result["risk_level"],
            "action": risk_result["action"],
        }

    finally:
        # Clean up the temporary audio file after processing
        if os.path.exists(temp_file_path):
            os.remove(temp_file_path)
