import librosa
import numpy as np

def extract_features(file_path: str):
    # Load audio file (resamples to 16kHz automatically)
    audio, sample_rate = librosa.load(file_path, sr=16000)
    # Extract 40 MFCC features and average them across time
    mfccs = librosa.feature.mfcc(y=audio, sr=sample_rate, n_mfcc=40)
    return np.mean(mfccs.T, axis=0)
