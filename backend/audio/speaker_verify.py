import numpy as np
from scipy.spatial.distance import cosine
from backend.audio.preprocessing import extract_features

def verify_speaker(enrolled_audio_path: str, test_audio_path: str, threshold: float = 0.85):
    enrolled_features = extract_features(enrolled_audio_path)
    test_features = extract_features(test_audio_path)

    # Calculate similarity (1.0 means identical)
    similarity = 1 - cosine(enrolled_features, test_features)
    is_verified = similarity >= threshold
    return bool(is_verified), round(float(similarity), 2)
