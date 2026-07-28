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

#  Confusion Matrices  (Figure 3.9 — needed for 3.5.5 evaluation)
from sklearn.metrics import confusion_matrix, precision_recall_curve

fig, axes = plt.subplots(1, 3, figsize=(15, 4.5))
for ax, (name, preds) in zip(
    axes,
    [("Logistic Regression", lr_preds), ("Random Forest", rf_preds), ("LightGBM", lgbm_preds)],
):
    cm = confusion_matrix(y_test, preds)
    sns.heatmap(
        cm, annot=True, fmt=",d", cmap="Blues", cbar=False, ax=ax,
        xticklabels=["No CVD", "CVD"], yticklabels=["No CVD", "CVD"],
    )
    ax.set_title(name)
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
plt.suptitle("Confusion Matrix Comparison", fontsize=14, fontweight="bold")
plt.tight_layout()
plt.savefig("../data/processed/confusion_matrices.png", dpi=150, bbox_inches="tight")
plt.close()
print("Confusion matrices saved")

#  Precision-Recall Curves  (Figure 3.10 — 3.5.5, class-imbalance-sensitive metric)
plt.figure(figsize=(7, 6))
for name, probs, colour in [
    ("Logistic Regression", lr_probs,   "steelblue"),
    ("Random Forest",       rf_probs,   "tomato"),
    ("LightGBM",            lgbm_probs, "green"),
]:
    precision, recall, _ = precision_recall_curve(y_test, probs)
    plt.plot(recall, precision, color=colour, label=name)

plt.xlabel("Recall")
plt.ylabel("Precision")
plt.title("Precision-Recall Curve Comparison")
plt.legend(loc="lower left")
plt.tight_layout()
plt.savefig("../data/processed/precision_recall_combined.png", dpi=150, bbox_inches="tight")
plt.close()
print("Precision-recall curves saved")

#  Metrics Comparison Bar Chart  (Figure 3.11 — the key chart for 3.5.6 justification)
metrics_data = {
    "Logistic Regression": {
        "Accuracy": accuracy_score(y_test, lr_preds),
        "Precision": precision_score(y_test, lr_preds),
        "Recall": recall_score(y_test, lr_preds),
        "F1": f1_score(y_test, lr_preds),
        "AUC-ROC": roc_auc_score(y_test, lr_probs),
    },
    "Random Forest": {
        "Accuracy": accuracy_score(y_test, rf_preds),
        "Precision": precision_score(y_test, rf_preds),
        "Recall": recall_score(y_test, rf_preds),
        "F1": f1_score(y_test, rf_preds),
        "AUC-ROC": roc_auc_score(y_test, rf_probs),
    },
    "LightGBM": {
        "Accuracy": accuracy_score(y_test, lgbm_preds),
        "Precision": precision_score(y_test, lgbm_preds),
        "Recall": recall_score(y_test, lgbm_preds),
        "F1": f1_score(y_test, lgbm_preds),
        "AUC-ROC": roc_auc_score(y_test, lgbm_probs),
    },
}
metrics_df = pd.DataFrame(metrics_data).T  # rows = models, cols = metrics

ax = metrics_df.plot(kind="bar", figsize=(9, 5.5), rot=0, colormap="viridis")
ax.set_title("Model Performance Comparison")
ax.set_ylabel("Score")
ax.set_ylim(0, 1)
ax.legend(loc="lower right")
plt.tight_layout()
plt.savefig("../data/processed/metrics_comparison.png", dpi=150, bbox_inches="tight")
plt.close()
print("Metrics comparison chart saved")
print(metrics_df.round(4))

#  LightGBM Training Curve  (Figure 3.5 — 3.5.4, shows convergence / overfitting check)
# Re-fit LightGBM with an eval_set to then plot train vs. validation loss per boosting round.
lgbm_eval_model = LGBMClassifier(
    n_estimators=200,
    learning_rate=0.05,
    max_depth=6,
    num_leaves=31,
    random_state=42,
)
lgbm_eval_model.fit(
    X_train, y_train,
    eval_set=[(X_train, y_train), (X_test, y_test)],
    eval_names=["train", "validation"],
    eval_metric="binary_logloss",
)
results = lgbm_eval_model.evals_result_
plt.figure(figsize=(7, 5))
plt.plot(results["train"]["binary_logloss"], label="Train")
plt.plot(results["validation"]["binary_logloss"], label="Validation")
plt.xlabel("Boosting Round")
plt.ylabel("Binary Log Loss")
plt.title("LightGBM Training vs. Validation Loss")
plt.legend()
plt.tight_layout()
plt.savefig("../data/processed/lgbm_training_curve.png", dpi=150, bbox_inches="tight")
plt.close()
print("LightGBM training curve saved")

#  Dataset Demographic Breakdown  (for the Ethics/Fairness subsection)
# 'gender' is present in the SHAP plot, so it's already an available column.
if "gender" in df.columns:
    fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))

    df["gender"].value_counts().sort_index().plot(
        kind="bar", ax=axes[0], color=["#4C72B0", "#DD8452"]
    )
    axes[0].set_title("Dataset Composition by Gender")
    axes[0].set_xlabel("Gender (dataset encoding)")
    axes[0].set_ylabel("Count")
    axes[0].tick_params(axis="x", rotation=0)

    age_bins = pd.cut(df["age"], bins=[0, 40, 45, 50, 55, 60, 65, 100])
    age_bins.value_counts().sort_index().plot(kind="bar", ax=axes[1], color="#55A868")
    axes[1].set_title("Dataset Composition by Age Band")
    axes[1].set_xlabel("Age band")
    axes[1].set_ylabel("Count")
    axes[1].tick_params(axis="x", rotation=45)

    plt.tight_layout()
    plt.savefig("../data/processed/demographic_breakdown.png", dpi=150, bbox_inches="tight")
    plt.close()
    print("Demographic breakdown saved")