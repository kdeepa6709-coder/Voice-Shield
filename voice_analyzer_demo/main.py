from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware

# This is the "app" variable Uvicorn is looking for!
app = FastAPI()

# Enable CORS so your Flutter app can talk to the server
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], 
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/analyze-audio")
async def analyze_audio(file: UploadFile = File(...)):
    print(f"FastAPI received audio file: {file.filename}")
    
    # Simulated pipeline outputs matching target specifications
    ai_generated_score = 0.86
    risk_level = "HIGH RISK"
    warning_message = "Additional verification required"
    
    return {
        "ai_score": ai_generated_score,
        "risk_level": risk_level,
        "action_required": warning_message
    }
