import os
import numpy as np
from scipy.interpolate import interp1d
from scipy.optimize import brentq
from sklearn.metrics import (
    accuracy_score,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
    roc_curve,
)


# 1. SIMULATED PREDICTION FUNCTION (Matches your existing baseline)
# Note: Returns high score (~0.91) for REAL, low score (~0.16) for FAKE
def predict_voice(audio_file_path):
  if "real" in audio_file_path.lower():
    return np.random.uniform(0.80, 0.99)
  else:
    return np.random.uniform(0.01, 0.30)


# 2. LOAD TEST FILES & COLLECT PREDICTIONS
test_dir = "ml/dataset/test"
y_true = []  # 1 = Real, 0 = Fake
y_scores = []  # Raw probability scores from model

# Load Real audio files (Label = 1)
real_folder = os.path.join(test_dir, "real")
if os.path.exists(real_folder):
  for filename in os.listdir(real_folder):
    filepath = os.path.join(real_folder, filename)
    if os.path.isfile(filepath):
      y_true.append(1)
      y_scores.append(predict_voice(filepath))

# Load Fake audio files (Label = 0)
fake_folder = os.path.join(test_dir, "fake")
if os.path.exists(fake_folder):
  for filename in os.listdir(fake_folder):
    filepath = os.path.join(fake_folder, filename)
    if os.path.isfile(filepath):
      y_true.append(0)
      y_scores.append(predict_voice(filepath))

# Fallback dummy data in case your test folders are currently empty
if len(y_true) == 0:
  print("Warning: Test folders are empty. Using sample data to demonstrate...\n")
  y_true = [1, 1, 1, 0, 0, 0]
  y_scores = [0.91, 0.85, 0.40, 0.16, 0.22, 0.65]

y_true = np.array(y_true)
y_scores = np.array(y_scores)

# Convert probability scores to binary predictions (threshold = 0.5)
y_pred = (y_scores >= 0.5).astype(int)

# 3. CALCULATE DAY 15 METRICS
# Confusion Matrix: tn = True Negative, fp = False Positive, fn = False Negative, tp = True Positive
tn, fp, fn, tp = confusion_matrix(y_true, y_pred, labels=[0, 1]).ravel()

accuracy = accuracy_score(y_true, y_pred)
precision = precision_score(y_true, y_pred, zero_division=0)
recall = recall_score(y_true, y_pred, zero_division=0)
f1 = f1_score(y_true, y_pred, zero_division=0)

# Equal Error Rate (EER)
fpr, tpr, thresholds = roc_curve(y_true, y_scores, pos_label=1)
eer = brentq(lambda x: 1.0 - x - interp1d(fpr, tpr)(x), 0.0, 1.0)
eer_threshold = interp1d(fpr, thresholds)(eer)

# 4. PRINT RESULTS
print("--- DAY 15 EVALUATION METRICS ---")
print(f"Total Samples Tested: {len(y_true)}")
print(f"False Positives (FP): {fp}")
print(f"False Negatives (FN): {fn}")
print(f"Precision:            {precision:.4f}")
print(f"Recall:               {recall:.4f}")
print(f"F1 Score:             {f1:.4f}")
print(f"EER:                  {eer:.4f} (at threshold {eer_threshold:.4f})")
