import os
import sys
import uuid
import joblib
import numpy as np
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
if BASE_DIR not in sys.path:
    sys.path.append(BASE_DIR)

from audio.preprocessing import extract_features  # type: ignore
from risk_engine import assess_risk  # type: ignore

UPLOAD_DIR = os.path.join(BASE_DIR, "temp_uploads")
MODEL_DIR = os.path.join(BASE_DIR, "model")
os.makedirs(UPLOAD_DIR, exist_ok=True)
os.makedirs(MODEL_DIR, exist_ok=True)

# Automatically find your .pkl model file inside backend/model/
MODEL_PATH = os.path.join(MODEL_DIR, "voice_shield_baseline.pkl")
if not os.path.exists(MODEL_PATH):
    pkl_files = [f for f in os.listdir(MODEL_DIR) if f.endswith(".pkl")]
    if pkl_files:
        MODEL_PATH = os.path.join(MODEL_DIR, pkl_files[0])

model = joblib.load(MODEL_PATH) if os.path.exists(MODEL_PATH) else None

app = FastAPI(title="Voice Shield API")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def health():
    return {
        "status": "ok",
        "model_loaded": model is not None,
        "model_file": os.path.basename(MODEL_PATH) if model is not None else "None",
    }


@app.post("/analyze")
@app.post("/analyze-audio")
async def analyze(file: UploadFile = File(...)):
    if model is None:
        raise HTTPException(
            status_code=500,
            detail=f"No .pkl model file found inside {MODEL_DIR}",
        )

    ext = os.path.splitext(file.filename or "")[1] or ".wav"
    path = os.path.join(UPLOAD_DIR, f"{uuid.uuid4().hex}{ext}")

    with open(path, "wb") as f:
        f.write(await file.read())

    try:
        feats = extract_features(path)
        feats_2d = np.array(feats).reshape(1, -1)

        classes = list(model.classes_)
        ai_index = classes.index(1) if 1 in classes else 0
        prob = float(model.predict_proba(feats_2d)[0][ai_index])

        return assess_risk(prob)
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))
    finally:
        if os.path.exists(path):
            os.remove(path)
