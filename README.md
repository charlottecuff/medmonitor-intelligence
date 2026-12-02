# MedMonitor Intelligence

<img width="452" height="220" alt="MedMonitor Intelligence logo" src="https://github.com/user-attachments/assets/69ea077b-03be-4ce3-a30b-bf51f45bbc98" />
<img width="1766" height="603" alt="MedMonitor Intelligence app screens" src="https://github.com/user-attachments/assets/13812d3a-ebb0-44ce-b680-4bf01bdb47ed" />

**An iOS app that estimates a user's risk of cardiovascular disease on-device, explains each prediction, and protects health data by design.**

Final-year dissertation project (COMP30151), BSc Mathematics and Computer Science, Nottingham Trent University, 2026. All code is my own work.

> Published as a portfolio piece. It is a research prototype, not a medical device, and does not give medical advice.

---

## What it does

- **Cardiovascular risk prediction:** a LightGBM model, converted to **Core ML**, runs entirely on the device, so health data never leaves the phone for inference.
- **Explainable results:** **SHAP** values show which factors (for example blood pressure, cholesterol or activity) drove each user's risk score.
- **Health tracking:** reads steps and cardio fitness from **HealthKit**, and lets users log symptoms and medications.
- **Behaviour change:** step goals that adapt over time, achievements and badges, and reminder notifications.
- **Trends:** charts of risk score, steps and cardio fitness over time.

## Security and privacy

Health data is **special category data** under UK GDPR, so security was designed in from the start rather than added at the end.

| Control | Implementation |
|---|---|
| **Credential storage** | Passwords hashed with CryptoKit (HMAC-SHA256) using a **unique salt per user**; salts and hashes stored in the **iOS Keychain** with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` |
| **Encryption at rest** | Core Data store protected with `FileProtectionType.complete`, so data is encrypted whenever the device is locked |
| **Authentication** | Face ID / Touch ID via the LocalAuthentication framework |
| **Session management** | Automatic sign-out after **5 minutes** of inactivity |
| **Data minimisation** | All processing and ML inference happens on-device; no health data is sent to a server |
| **Governance** | A **Data Protection Impact Assessment (DPIA)**, with the design reviewed against UK GDPR and the **NHS DTAC** (Digital Technology Assessment Criteria) |

**What I'd improve next:** HMAC-SHA256 is fast to compute, which helps an attacker brute-force stolen hashes. I would move to a deliberately slow key-derivation function such as PBKDF2 with a high iteration count, or Argon2.

---

## Machine-learning pipeline

The model was trained in Python (`ml_pipeline/`) on the public, anonymised **[Cardiovascular Disease dataset](https://www.kaggle.com/datasets/sulianova/cardiovascular-disease-dataset)** from Kaggle (70,000 records). The dataset is not included in this repository; download it into `ml_pipeline/data/raw/` to retrain.

1. **Data cleaning and exploration** (`notebooks/CVD_data.py`): removing implausible blood-pressure and height/weight values
2. **Training and comparison** (`notebooks/train.py`): logistic regression, random forest and LightGBM, compared on accuracy, AUC-ROC and F1
3. **Explainability:** SHAP summary of feature importance
4. **Deployment** (`scripts/convert_to_coreml.py`): conversion of the chosen model to Core ML for on-device use

| ROC curves | SHAP feature importance |
|---|---|
| <img src="ml_pipeline/data/processed/roc_combined.png" width="400" alt="ROC curves for the three models"> | <img src="ml_pipeline/data/processed/shap_summary.png" width="400" alt="SHAP summary plot"> |

---

## Architecture

SwiftUI app using **MVVM** with a repository layer and dependency injection:

```
MedMonitor_Intelligence/
├── Models/          # User, HealthProfile, RiskScore, Symptom, Medication, goals, achievements
├── Repositories/    # data access for each model (Core Data)
├── Services/
│   ├── Authentication/   # registration, sign-in, salted hashing
│   ├── Security/         # Keychain manager, biometric authentication
│   ├── ML/               # Core ML inference, risk analysis, symptom–risk correlation
│   ├── Health/           # HealthKit integration
│   ├── Persistence/      # encrypted Core Data store
│   └── Notifications/
├── ViewModels/
├── Views/
└── Utilities/       # session timeout, dependency container, accessibility helpers
```

**Testing:** unit tests for the health, medication and step-goal repositories, step-goal analysis and symptom–risk correlation, plus UI tests for the risk-assessment flow.

## Tech stack

Swift · SwiftUI · Core ML · Core Data · HealthKit · CryptoKit · LocalAuthentication · Keychain · Python · LightGBM · scikit-learn · SHAP

## Running it

1. Clone the repository and open `MedMonitor_Intelligence/MedMonitor_Intelligence.xcodeproj` in Xcode.
2. Build and run on an iPhone or the simulator. HealthKit data is only available on a real device.

---

**Charlotte Cuff**, BSc Mathematics and Computer Science (2:1), Nottingham Trent University
[Portfolio](https://charlottecuff.github.io) · [LinkedIn](https://www.linkedin.com/in/charlotte-a-cuff)
