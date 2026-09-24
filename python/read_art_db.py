
## Imports
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt


## Load Data
# Replace 'your_paintings.csv' with your actual CSV file path
df = pd.read_excel('art_db.xlsx')
print(df.head())
print(df.info())

#check per column if there are empty fields - that should be adjusted
print(df.isnull().sum())

## Data Preparation
# Drop the column you want to predict (for classification)
X = df.drop(columns=['main/other'])
y = df['main/other']

