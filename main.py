from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from backend.risk_engine import calculate_risk_score

app = FastAPI()

# Allow your Flutter app to talk to the backend server safely
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/analyze-audio")
async def analyze_audio(file: UploadFile = File(...)):
    """
    Receives an audio file from Flutter, simulates audio preprocessing/ML model,
    runs the risk engine, and returns a prevention action plan.
    """
    # 1. Simulating Audio Preprocessing & ML Model outputs from your prototype requirements
    # In a full production build, your model would analyze the raw `file` bytes here.
    simulated_deepfake_prob = 0.86  # 86% AI-generated
    simulated_speaker_match = 0.31  # Low match score
    simulated_context_score = 0.0   # Clear context
    
    # 2. Process through our Day 13 Risk Engine
    engine_result = calculate_risk_score(
        fake_probability=simulated_deepfake_prob,
        speaker_match_score=simulated_speaker_match,
        contextual_anomaly_score=simulated_context_score
    )
    
    # 3. Return the JSON response to the Flutter frontend
    return {
        "status": "success",
        "filename": file.filename,
        "deepfake_probability": simulated_deepfake_prob,
        "speaker_match": simulated_speaker_match,
        "risk_level": engine_result["severity"],
        "actions": engine_result["actions"]
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
