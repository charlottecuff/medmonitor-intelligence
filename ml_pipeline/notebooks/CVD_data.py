import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

#  Load data
df = pd.read_csv(
    "../data/raw/cardio_train.csv",
    sep=";",
    index_col="id"
)

# Convert age from days to years for readability
df["age"] = (df["age"] / 365).round(1)

print("=" * 50)
print(" RAW SHAPE & COLUMNS")
print("=" * 50)
print(f"Rows: {df.shape[0]:,}  |  Columns: {df.shape[1]}")
print(f"Columns: {list(df.columns)}")

#  Data types
print("\n" + "=" * 50)
print("2. DATA TYPES")
print("=" * 50)
print(df.dtypes)

#  Null check
print("\n" + "=" * 50)
print("NULL VALUES")
print("=" * 50)
null_counts = df.isnull().sum()
print(null_counts)
print(f"\nTotal nulls: {null_counts.sum()}")

#   Descriptive statistics
print("\n" + "=" * 50)
print("DESCRIPTIVE STATISTICS (raw)")
print("=" * 50)
print(df.describe().round(2))

#  Data cleaning
# Engineer BMI before dropping height/weight
df["bmi"] = (df["weight"] / ((df["height"] / 100) ** 2)).round(1)

# Recode gender from the dataset's native 1/2 encoding to 0/1
df["gender"] = df["gender"] - 1

# Remove physiologically impossible outliers
raw_rows = len(df)
df = df[df["ap_hi"].between(60, 250)]
df = df[df["ap_lo"].between(40, 150)]
df = df[df["ap_hi"] > df["ap_lo"]]          # systolic must be > diastolic
df = df[df["bmi"].between(10, 60)]
removed_rows = raw_rows - len(df)

# Drop redundant columns now bmi is engineered
df = df.drop(columns=["height", "weight"])

print("\n" + "=" * 50)
print("CLEANING SUMMARY")
print("=" * 50)
print(f"Raw rows:      {raw_rows:,}")
print(f"Removed rows:  {removed_rows:,} (physiologically implausible BP/BMI)")
print(f"Cleaned rows:  {len(df):,}")

#  Class distribution (post-cleaning)
print("\n" + "=" * 50)
print("CLASS DISTRIBUTION (cardio) — cleaned dataset")
print("=" * 50)
class_counts = df["cardio"].value_counts()
class_pct = df["cardio"].value_counts(normalize=True) * 100
dist = pd.DataFrame({"Count": class_counts, "Percentage": class_pct.round(2)})
dist.index = ["No CVD (0)", "CVD (1)"]
print(dist)

#  EDA Plots — generated on the CLEANED dataset
fig, axes = plt.subplots(2, 3, figsize=(16, 10))
fig.suptitle(f"CVD Dataset — Exploratory Data Analysis (Cleaned, n={len(df):,})", fontsize=14, fontweight="bold")

# Class balance
axes[0, 0].bar(["No CVD", "CVD"], class_counts.values, color=["steelblue", "tomato"])
axes[0, 0].set_title("Class Distribution")
axes[0, 0].set_ylabel("Count")
for i, v in enumerate(class_counts.values):
    axes[0, 0].text(i, v + 200, f"{v:,}", ha="center")

# Age distribution
axes[0, 1].hist(df["age"], bins=30, color="steelblue", edgecolor="white")
axes[0, 1].set_title("Age Distribution (years)")
axes[0, 1].set_xlabel("Age")

# Blood pressure
axes[0, 2].hist(df["ap_hi"], bins=40, color="tomato", edgecolor="white", alpha=0.7, label="Systolic")
axes[0, 2].hist(df["ap_lo"], bins=40, color="steelblue", edgecolor="white", alpha=0.7, label="Diastolic")
axes[0, 2].set_title("Blood Pressure Distribution")
axes[0, 2].legend()

# Cholesterol levels
chol_labels = ["Normal", "Above Normal", "Well Above"]
chol_counts = df["cholesterol"].value_counts().sort_index()
axes[1, 0].bar(chol_labels, chol_counts.values, color=["green", "orange", "red"])
axes[1, 0].set_title("Cholesterol Levels")
axes[1, 0].set_ylabel("Count")

# BMI distribution
axes[1, 1].hist(df["bmi"], bins=40, color="purple", edgecolor="white", alpha=0.8)
axes[1, 1].set_title("BMI Distribution")
axes[1, 1].set_xlabel("BMI")

# Correlation heatmap
corr = df[["age", "ap_hi", "ap_lo", "cholesterol", "gluc", "bmi", "cardio"]].corr()
sns.heatmap(corr, annot=True, fmt=".2f", cmap="coolwarm", ax=axes[1, 2], linewidths=0.5)
axes[1, 2].set_title("Feature Correlation")

plt.tight_layout()
plt.savefig("../data/processed/eda_overview.png", dpi=150, bbox_inches="tight")
plt.close()
print("\nPlot saved to data/processed/eda_overview.png (reflects cleaned data)")

# Save cleaned data
df.to_csv("../data/processed/cardio_clean.csv", index=False)
print(f"Saved {len(df):,} rows to data/processed/cardio_clean.csv")
