# Berlin Land-Cover Classification Using Spectral and Spectral-Temporal Features

## Project Overview

This project investigates the use of **Random Forest (RF) machine learning** for land-cover classification in western Berlin, Germany, using Sentinel-2 spectral reflectance and annual vegetation-index metrics.

Two predictor datasets are compared:

- **Best Available Pixel (BAP):** Sentinel-2 spectral reflectance composites.
- **Spectral-Temporal Metrics (STM):** Annual Enhanced Vegetation Index (EVI) metrics.

The objective is to evaluate how spectral and spectral-temporal information influence land-cover classification performance.

## Research Objectives

1. Develop a Random Forest land-cover classification model using Sentinel-2 BAP reflectance data.
2. Develop a second model using annual EVI spectral-temporal metrics.
3. Evaluate both models using the same training and validation samples.
4. Compare classification accuracy and class-specific performance.
5. Examine the contribution of predictor variables to model performance.

## Study Area

The study area is located in western Berlin, Germany.

- Spatial extent: 6 × 6 km
- Spatial resolution: 10 m
- Coordinate reference system: EPSG:3035
- Classification year: 2020

## Land-Cover Classes

Five land-cover classes were considered:

1. Water
2. Deciduous forest
3. Grassland
4. Built-up
5. Coniferous forest

The reference dataset contained 416 samples, divided into 315 training samples and 101 validation samples.

## Input Datasets

### 1. Sentinel-2 BAP Reflectance

The BAP dataset contained 10 spectral predictor bands:

BLUE, GREEN, RED, RE1, RE2, RE3, BNIR, NIR, SWIR1 and SWIR2.

### 2. Annual EVI Spectral-Temporal Metrics

The STM dataset contained nine annual EVI metrics:

- EVI maximum
- EVI median
- EVI minimum
- EVI range
- EVI mean
- EVI standard deviation
- EVI p10
- EVI p90
- EVI p90–p10

## Methodology

The workflow included:

1. Preparation of raster predictor datasets.
2. Loading and preparation of reference samples.
3. Separation of training and validation samples.
4. Training Random Forest classification models.
5. Prediction of land-cover classes.
6. Generation of classification maps.
7. Accuracy assessment using confusion matrices.
8. Comparison of spectral and spectral-temporal models.
9. Examination of predictor-variable importance.

Both models used 500 decision trees and a random seed of 2020.

## Results

### Overall Accuracy

| Model | Validation Accuracy |
|---|---:|
| Sentinel-2 BAP | 89.11% |
| Annual EVI STM | 78.22% |

The BAP model achieved an overall validation accuracy approximately 10.89 percentage points higher than the EVI-STM model.

### Key Observations

- The BAP model achieved stronger overall classification performance.
- The EVI-STM model performed relatively well for grassland identification.
- Built-up areas showed lower user accuracy in the EVI-STM classification.
- The results demonstrate the value of spectral reflectance information for this particular classification experiment.

## Tools and Technologies

- R
- RStudio
- Random Forest (`randomForest`)
- Raster and vector geospatial data processing
- Sentinel-2
- GeoPackage
- Confusion matrix and accuracy assessment

## Repository Structure

```text
berlin-landcover-spectral-temporal-classification/
│
├── README.md
├── .gitignore
│
├── scripts/
│   └── Week08_RF_Classification.R
│
├── results/
│   ├── BAP/
│   ├── STM/
│   └── model_comparison.csv
│
├── figures/
│   ├── BAP_classification_map.png
│   ├── STM_classification_map.png
│   └── model_comparison.png
│
└── data/
    └── README.md
```

*The structure above describes the intended organization; add folders and files as they become available.*

## Limitations

- The validation dataset contains 101 samples.
- The results are specific to the selected study area, reference samples, predictors and model configuration.
- Reference labels should not be interpreted as independently field-verified unless their origin confirms this.
- Spatial dependence between training and validation samples may influence accuracy estimates.

## Data Availability

The original raster datasets and reference samples were obtained for the remote-sensing classification exercise. They are not included in this repository pending confirmation of redistribution permissions.

## Future Work

Potential extensions include:

- Testing additional machine-learning algorithms.
- Exploring spatial cross-validation.
- Evaluating additional spectral and vegetation indices.
- Investigating feature selection and predictor importance.
- Extending the workflow to planetary remote-sensing applications.

## Author

**Gowsiga Arasu**

MSc Planetary Science and Space Exploration  
Freie Universität Berlin

Research interests: Remote Sensing, GIS, Geospatial Data Science, Machine Learning and Planetary Geosciences.

---

*This repository documents a comparative geospatial machine-learning classification experiment using R.*
