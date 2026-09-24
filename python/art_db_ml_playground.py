
# Painting Machine Learning Playground

## Imports
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.cluster import KMeans
from sklearn.decomposition import PCA
from sklearn.metrics import classification_report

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

# Convert categorical features to numerical (one-hot encoding)
X_encoded = pd.get_dummies(X)


## Classification: Predicting Painting Type
X_train, X_test, y_train, y_test = train_test_split(X_encoded, y, test_size=0.2, random_state=42)

model = RandomForestClassifier()
model.fit(X_train, y_train)

y_pred = model.predict(X_test)
print('--- Classification Report ---')
print(classification_report(y_test, y_pred))

## Clustering Paintings (Unsupervised)
kmeans = KMeans(n_clusters=4, random_state=42)
clusters = kmeans.fit_predict(X_encoded)

df['cluster'] = clusters

plt.scatter(df['aspectratio'], df['area'], c=df['cluster'])
plt.xlabel('AR')
plt.ylabel('area')
plt.title('Painting Clusters')
plt.show()

## Visualizing High-Dimensional Data (PCA)
pca = PCA(n_components=2)
components = pca.fit_transform(X_encoded)

plt.scatter(components[:, 0], components[:, 1], c=clusters)
plt.title('PCA Projection of Paintings')
plt.xlabel('PCA 1')
plt.ylabel('PCA 2')
plt.show()
dum=1
