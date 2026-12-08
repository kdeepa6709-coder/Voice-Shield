import os
import numpy as np
import soundfile as sf

OUTPUT_ROOT = "ml/dataset"
SAMPLES_PER_CLASS = 15 
SAMPLING_RATE = 16000
DURATION_SECONDS = 3

print("Creating local testing dataset pipeline...")

# Direct layout mapping loop
for local_split in ["train", "validation", "test"]:
    print(f"\nPopulating {local_split} folder structures...")
    
    for label_str in ["real", "fake"]:
        dest_dir = os.path.join(OUTPUT_ROOT, local_split, label_str)
        os.makedirs(dest_dir, exist_ok=True)
        
        # Determine unique frequency variations based on real vs fake profiles
        base_freq = 440.0 if label_str == "real" else 880.0
        
        for index in range(SAMPLES_PER_CLASS):
            filename = f"sample_{index}.wav"
            dest_path = os.path.join(dest_dir, filename)
            
            # Generate continuous mathematical audio array values
            t = np.linspace(0, DURATION_SECONDS, int(SAMPLING_RATE * DURATION_SECONDS), endpoint=False)
            # Add a slight phase shift for each individual index step
            audio_signal = np.sin(2 * np.pi * (base_freq + index * 5) * t)
            
            # Standardize amplitude values safely
            audio_signal = audio_signal / np.max(np.abs(audio_signal))
            
            # Write directly to the local directory path
            sf.write(dest_path, audio_signal, SAMPLING_RATE)
            
    print(f"Completed {local_split}: Created {SAMPLES_PER_CLASS} real sample audio files and {SAMPLES_PER_CLASS} fake sample audio files.")

print("\n🎉 Day 10 Pipeline Setup Task Complete!")
