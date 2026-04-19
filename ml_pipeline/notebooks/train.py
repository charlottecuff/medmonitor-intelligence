import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from lightgbm import LGBMClassifier
from sklearn.metrics import (
    accuracy_score, roc_auc_score, f1_score,
    precision_score, recall_score, classification_report
)


#  Load data 
df = pd.read_csv("../data/processed/cardio_clean.csv")
# splitting the data into target and features: this is done so that my ML model does
# not 'see' the answer during training 
X = df.drop(columns=["cardio"])
y = df["cardio"]

# splitting the data into train and test sets:
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)   
print(f"Training set: {X_train.shape[0]:,} rows")
print(f"Test set:     {X_test.shape[0]:,} rows")

scaler = StandardScaler()

# Define which columns need scaling
continuous_cols = ["age", "ap_hi", "ap_lo", "bmi"]

# Fit on training data only, then transform both sets
X_train[continuous_cols] = scaler.fit_transform(X_train[continuous_cols])
X_test[continuous_cols] = scaler.transform(X_test[continuous_cols])

# Logistic Regression:


lr_model = LogisticRegression(max_iter=1000, random_state=42)
lr_model.fit(X_train, y_train)

# Predict on test set
lr_preds = lr_model.predict(X_test)
lr_probs = lr_model.predict_proba(X_test)[:, 1]  # probability scores for AUC-ROC



rf_model = RandomForestClassifier(
    n_estimators=100,      # 100 trees
    max_features="sqrt",   # each split considers square root of n features — reduces tree correlation
    bootstrap=True,        # bootstrapping enabled
    max_depth=None,        # trees grow fully
    random_state=42
)
rf_model.fit(X_train, y_train)

rf_preds = rf_model.predict(X_test)
rf_probs = rf_model.predict_proba(X_test)[:, 1]

# LightGMB Model:

lgbm_model = LGBMClassifier(
    n_estimators=200,
    learning_rate=0.05,
    max_depth=6,
    num_leaves=31,
    random_state=42
)
lgbm_model.fit(X_train, y_train)

lgbm_preds = lgbm_model.predict(X_test)
lgbm_probs = lgbm_model.predict_proba(X_test)[:, 1]

# model evaluation 

def evaluate_model(name, y_test, preds, probs):
    print(f"\n{'='*40}")
    print(f"  {name}")
    print(f"{'='*40}")
    print(f"Accuracy:  {accuracy_score(y_test, preds):.4f}")
    print(f"AUC-ROC:   {roc_auc_score(y_test, probs):.4f}")
    print(f"F1 Score:  {f1_score(y_test, preds):.4f}")
    print(f"Precision: {precision_score(y_test, preds):.4f}")
    print(f"Recall:    {recall_score(y_test, preds):.4f}")
    print(f"\n{classification_report(y_test, preds, target_names=['No CVD', 'CVD'])}")

evaluate_model("Logistic Regression", y_test, lr_preds, lr_probs)
evaluate_model("Random Forest",       y_test, rf_preds, rf_probs)
evaluate_model("LightGBM",            y_test, lgbm_preds, lgbm_probs)

#  SHAP Analysis on LightGBM 
import shap
import joblib

explainer = shap.TreeExplainer(lgbm_model)
shap_values = explainer.shap_values(X_test)

# Summary plot — shows feature importance + direction of effect
shap.summary_plot(shap_values, X_test, show=False)
plt.savefig("../data/processed/shap_summary.png", dpi=150, bbox_inches="tight")
plt.close()
print("SHAP summary plot saved")

#  Save best model and scaler 
joblib.dump(lgbm_model, "../models/trained/lgbm_model.pkl")
joblib.dump(scaler, "../models/trained/scaler.pkl")
print("Model and scaler saved to models/trained/")

#  ROC Curves 
from sklearn.metrics import roc_curve

def plot_roc_curve(name, y_test, probs, filename):
    fpr, tpr, _ = roc_curve(y_test, probs)
    auc = roc_auc_score(y_test, probs)
    plt.figure(figsize=(6, 5))
    plt.plot(fpr, tpr, color="steelblue", label=f"AUC = {auc:.4f}")
    plt.plot([0, 1], [0, 1], "k--")
    plt.xlabel("False Positive Rate")
    plt.ylabel("True Positive Rate")
    plt.title(f"{name} ROC Curve")
    plt.legend()
    plt.tight_layout()
    plt.savefig(f"../data/processed/{filename}", dpi=150, bbox_inches="tight")
    plt.close()

plot_roc_curve("Logistic Regression", y_test, lr_probs,   "roc_lr.png")
plot_roc_curve("Random Forest",       y_test, rf_probs,   "roc_rf.png")
plot_roc_curve("LightGBM",            y_test, lgbm_probs, "roc_lgbm.png")

# Combined ROC curve — all three models on one plot
plt.figure(figsize=(7, 6))
for name, probs, colour in [
    ("Logistic Regression", lr_probs,   "steelblue"),
    ("Random Forest",       rf_probs,   "tomato"),
    ("LightGBM",            lgbm_probs, "green"),
]:
    fpr, tpr, _ = roc_curve(y_test, probs)
    auc = roc_auc_score(y_test, probs)
    plt.plot(fpr, tpr, color=colour, label=f"{name} (AUC = {auc:.4f})")

plt.plot([0, 1], [0, 1], "k--", label="Random classifier")
plt.xlabel("False Positive Rate")
plt.ylabel("True Positive Rate")
plt.title("ROC Curve Comparison")
plt.legend(loc="lower right")
plt.tight_layout()
plt.savefig("../data/processed/roc_combined.png", dpi=150, bbox_inches="tight")
plt.close()
print("ROC curves saved to data/processed/")