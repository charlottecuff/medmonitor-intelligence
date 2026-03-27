import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from ucimlrepo import fetch_ucirepo


CVD = fetch_ucirepo(id=45)

X = CVD.data.features
y = CVD.data.targets

df = pd.concat([X, y], axis=1)

print(f" Shape: {df.shape}")
print(f"Number of patients: {len(df)}")
print(f"\n Columns: {list(df.columns)}")