install.packages(c("terra", "randomForest"))

# Load required packages
library(terra)
library(randomForest)


setwd("C:/Users/gowsi/Desktop/Advanced Remote Sensing/Week 08")

# Verify
getwd()

# Check data folder
dir.exists("data")


# Load June 2020 BAP composite
bap <- rast("data/BAP_20200601_reflectance.tif")

# Inspect band names
names(bap)

# Count spectral bands
nlyr(bap)

# ==================================================
# STEP 2: INSPECT BAP RASTER
# ==================================================

# Display raster information
bap

# Check spatial resolution
res(bap)

# Check coordinate reference system
crs(bap)

# Check raster dimensions
dim(bap)

# Check spatial extent
ext(bap)

# Check minimum and maximum values
global(bap, fun = "range", na.rm = TRUE)

# 1. Spatial resolution
res(bap)

# 2. Coordinate reference system
crs(bap)

# 3. Raster dimensions
dim(bap)

# 4. Geographic extent
ext(bap)

# 5. Raster summary
bap

# Check reference data file
file.exists("data/reference/reference_points.gpkg")


# Load reference points
ref <- vect("data/reference/reference_points.gpkg")

# Transform to BAP coordinate system
ref <- project(ref, crs(bap))

# Keep accepted reference points
ref <- ref[which(ref$keep == 1), ]

# Check samples per class and split
table(ref$class_name, ref$split)

# ==========================================
# STEP 3: EXTRACT PREDICTOR VALUES
# ==========================================

# Define predictor raster
predictors <- bap

# Create output folder
out_dir <- "output/BAP"

dir.create(
  out_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

# Define land-cover classes
class_names <- c(
  "Water",
  "Deciduous forest",
  "Grassland",
  "Built-up",
  "Coniferous forest"
)

# Define class colours
class_colours <- c(
  "#2878B5",
  "#247443",
  "#9ACD68",
  "#C65D58",
  "#164C48"
)

# Create class lookup table
class_key <- data.frame(
  class_id = 1:5,
  class_name = class_names,
  colour = class_colours
)

# Check predictor names
names(predictors)

# Extract spectral values at reference points
x <- extract(
  predictors,
  ref,
  ID = FALSE
)

# Retrieve reference point information
meta <- as.data.frame(ref)[, c(
  "sample_id",
  "source_id",
  "class_id",
  "split"
)]

# Combine reference information and spectral values
samples <- cbind(meta, x)

# Convert class IDs into categorical labels
samples$landcover <- factor(
  samples$class_id,
  levels = 1:5,
  labels = class_names
)

# Store predictor names
predictor_names <- names(predictors)

# Check extracted data
head(samples)

# Check for missing spectral values
all(is.finite(as.matrix(x)))

# Separate training data
training <- samples[samples$split == "training", ]

# Separate validation data
validation <- samples[samples$split == "validation", ]

# Check class distribution
table(samples$landcover, samples$split)

# Display first six training samples
head(training[, c("landcover", predictor_names[1:3])])

# Check whether all extracted values are valid
all(is.finite(as.matrix(x)))

# Count any missing or infinite values
sum(!is.finite(as.matrix(x)))

# Calculate mean reflectance for each land-cover class
mean_spectra <- aggregate(
  training[, names(bap)],
  by = list(class = training$landcover),
  FUN = mean
)

# Display mean spectral values
mean_spectra

# Plot mean spectral profiles
matplot(
  1:nlyr(bap),
  t(as.matrix(mean_spectra[, -1])),
  type = "l",
  lty = 1,
  lwd = 2,
  col = class_colours,
  xaxt = "n",
  xlab = "Spectral bands",
  ylab = "Mean reflectance"
)

# Add spectral band names
axis(
  1,
  at = 1:nlyr(bap),
  labels = names(bap),
  las = 2,
  cex.axis = 0.8
)

# Add legend
legend(
  "topleft",
  legend = mean_spectra$class,
  col = class_colours,
  lty = 1,
  lwd = 2,
  bty = "n",
  cex = 0.8
)

all(is.finite(as.matrix(x)))

"randomForest" %in% rownames(installed.packages())

packageVersion("randomForest")
library(randomForest)
# Check that the function is available
randomForest

# ==========================================
# STEP 4: TRAIN RANDOM FOREST
# ==========================================

# Set random seed for reproducibility
set.seed(2020)

# Train Random Forest classification model
rf <- randomForest(
  x = training[, predictor_names, drop = FALSE],
  y = training$landcover,
  ntree = 500,
  importance = TRUE
)

# Display model summary
rf

# Plot Random Forest error rate
plot(rf)

# Plot variable importance
varImpPlot(rf, type = 1)

# ==========================================
# STEP 5: INDEPENDENT VALIDATION
# ==========================================

# Predict land-cover classes
pred_validation <- predict(
  rf,
  newdata = validation[, predictor_names, drop = FALSE]
)

# Compare actual and predicted classes
confusion_matrix <- table(
  Actual = validation$landcover,
  Predicted = pred_validation
)

# Display confusion matrix
confusion_matrix

# Calculate overall accuracy
overall_accuracy <- sum(diag(confusion_matrix)) /
  sum(confusion_matrix)

# Display percentage
overall_accuracy * 100

# ==========================================
# STEP 5.3: CLASS-WISE ACCURACY
# ==========================================

# Correct predictions for each class
correct <- diag(confusion_matrix)

# Producer's accuracy
producers_accuracy <- correct / rowSums(confusion_matrix)

# User's accuracy
users_accuracy <- correct / colSums(confusion_matrix)

# Combine results
accuracy_table <- data.frame(
  Class = rownames(confusion_matrix),
  Producers_Accuracy = round(producers_accuracy * 100, 2),
  Users_Accuracy = round(users_accuracy * 100, 2)
)

# Display results
accuracy_table


# Save validation results

write.csv(
  as.data.frame.matrix(confusion_matrix),
  file.path(out_dir, "confusion_matrix.csv")
)

write.csv(
  accuracy_table,
  file.path(out_dir, "class_accuracy.csv"),
  row.names = FALSE
)

write.csv(
  data.frame(
    model = "BAP",
    n_validation = nrow(validation),
    overall_accuracy = overall_accuracy
  ),
  file.path(out_dir, "accuracy_summary.csv"),
  row.names = FALSE
)

write.csv(
  data.frame(
    sample_id = validation$sample_id,
    reference = validation$landcover,
    predicted = pred_validation
  ),
  file.path(out_dir, "validation_predictions.csv"),
  row.names = FALSE
)

# ==========================================
# STEP 6: CREATE CLASSIFICATION MAP
# ==========================================

# Convert predicted classes into integer IDs
predict_class <- function(model, data, ...) {
  as.integer(
    predict(model, newdata = data, type = "response")
  )
}

# Apply Random Forest to the complete BAP raster
classification <- terra::predict(
  predictors,
  rf,
  fun = predict_class,
  na.rm = TRUE
)

# Convert output into categorical raster
classification <- as.factor(classification)

# Assign class names
levels(classification) <- class_key[, c(
  "class_id",
  "class_name"
)]

# Display classification map
plot(
  classification,
  col = class_colours,
  main = "Land cover: Berlin 2020"
)

# Save classified raster
writeRaster(
  classification,
  file.path(out_dir, "landcover.tif"),
  overwrite = TRUE,
  datatype = "INT1U",
  gdal = "COMPRESS=LZW"
)

# Save class lookup table
write.csv(
  class_key,
  file.path(out_dir, "class_key.csv"),
  row.names = FALSE
)

# Save trained model
saveRDS(
  rf,
  file.path(out_dir, "random_forest.rds")
)

# Save classification raster
writeRaster(
  classification,
  file.path(out_dir, "landcover.tif"),
  overwrite = TRUE,
  datatype = "INT1U",
  gdal = "COMPRESS=LZW"
)

# Save class lookup table
write.csv(
  class_key,
  file.path(out_dir, "class_key.csv"),
  row.names = FALSE
)

# Save trained Random Forest model
saveRDS(
  rf,
  file.path(out_dir, "random_forest.rds")
)

# Check output files
list.files(out_dir)


# ==========================================
# EVI-STM CLASSIFICATION
# STEP 1: LOAD EVI METRICS
# ==========================================

# Load annual EVI spectral-temporal metrics
stm <- rast("data/STM_EVI_20200101_20201231.tif")

# Inspect metric names
names(stm)

# Count the number of metrics
nlyr(stm)

# Display raster information
stm

# Compare spatial geometry
compareGeom(
  bap,
  stm,
  stopOnError = TRUE
)

# Create separate STM output folder
out_dir_stm <- "output/STM"

dir.create(
  out_dir_stm,
  recursive = TRUE,
  showWarnings = FALSE
)

# Define EVI predictors
predictors_stm <- stm

# Check metric names
names(predictors_stm)

# ==========================================
# STEP 2.2: EXTRACT EVI METRICS
# ==========================================

# Extract EVI values at reference locations
x_stm <- terra::extract(
  predictors_stm,
  ref,
  ID = FALSE
)

# Combine reference information and EVI values
samples_stm <- cbind(meta, x_stm)

# Create land-cover categories
samples_stm$landcover <- factor(
  samples_stm$class_id,
  levels = 1:5,
  labels = class_names
)

# Inspect extracted data
head(samples_stm)

# ==========================================
# STEP 2.3: SPLIT TRAINING AND VALIDATION
# ==========================================

# Define EVI predictor names
predictor_names_stm <- names(predictors_stm)

# Separate training samples
training_stm <- samples_stm[
  samples_stm$split == "training",
]

# Separate validation samples
validation_stm <- samples_stm[
  samples_stm$split == "validation",
]

# Check class distribution
table(
  samples_stm$landcover,
  samples_stm$split
)

# Check missing or infinite values
all(is.finite(as.matrix(x_stm)))

# Count invalid values
sum(!is.finite(as.matrix(x_stm)))

# Check dataset dimensions
dim(samples_stm)
dim(training_stm)
dim(validation_stm)

# ==========================================
# STEP 3: TRAIN EVI RANDOM FOREST
# ==========================================

# Set random seed
set.seed(2020)

# Train Random Forest model
rf_stm <- randomForest(
  x = training_stm[, predictor_names_stm, drop = FALSE],
  y = training_stm$landcover,
  ntree = 500,
  importance = TRUE
)

# Display model summary
rf_stm

# Plot OOB error
plot(rf_stm)

# Plot EVI metric importance
varImpPlot(rf_stm, type = 1)

# ==========================================
# STEP 4: EVI MODEL VALIDATION
# ==========================================

# Predict validation samples
pred_validation_stm <- predict(
  rf_stm,
  newdata = validation_stm[
    , predictor_names_stm,
    drop = FALSE
  ]
)

# Create confusion matrix
confusion_matrix_stm <- table(
  Actual = validation_stm$landcover,
  Predicted = pred_validation_stm
)

# Display confusion matrix
confusion_matrix_stm

# Calculate overall accuracy
overall_accuracy_stm <- (
  sum(diag(confusion_matrix_stm)) /
    sum(confusion_matrix_stm)
) * 100

# Display overall accuracy
overall_accuracy_stm

# Producer's accuracy
producers_accuracy_stm <-
  diag(confusion_matrix_stm) /
  rowSums(confusion_matrix_stm)

# User's accuracy
users_accuracy_stm <-
  diag(confusion_matrix_stm) /
  colSums(confusion_matrix_stm)

# Create accuracy table
accuracy_table_stm <- data.frame(
  Class = rownames(confusion_matrix_stm),
  Producers_Accuracy = round(
    producers_accuracy_stm * 100, 2
  ),
  Users_Accuracy = round(
    users_accuracy_stm * 100, 2
  )
)

accuracy_table_stm

# ==========================================
# STEP 5: EVI-STM CLASSIFICATION MAP
# ==========================================

# Function to convert predicted classes to IDs
predict_class_stm <- function(model, data, ...) {
  as.integer(
    predict(model, newdata = data, type = "response")
  )
}

# Apply EVI Random Forest to the complete raster
classification_stm <- terra::predict(
  predictors_stm,
  rf_stm,
  fun = predict_class_stm,
  na.rm = TRUE
)

# Convert to categorical raster
classification_stm <- as.factor(classification_stm)

# Assign land-cover names
levels(classification_stm) <- class_key[, c(
  "class_id",
  "class_name"
)]

# Display EVI classification map
plot(
  classification_stm,
  col = class_colours,
  main = "Land cover: Berlin 2020 (EVI-STM)"
)

# Save classification raster
writeRaster(
  classification_stm,
  file.path(out_dir_stm, "landcover_STM.tif"),
  overwrite = TRUE,
  datatype = "INT1U",
  gdal = "COMPRESS=LZW"
)

# Save trained model
saveRDS(
  rf_stm,
  file.path(out_dir_stm, "random_forest_STM.rds")
)

# Save confusion matrix
write.csv(
  as.data.frame.matrix(confusion_matrix_stm),
  file.path(out_dir_stm, "confusion_matrix_STM.csv")
)

# Save accuracy table
write.csv(
  accuracy_table_stm,
  file.path(out_dir_stm, "class_accuracy_STM.csv"),
  row.names = FALSE
)

# Save overall accuracy
write.csv(
  data.frame(
    model = "EVI-STM",
    overall_accuracy = overall_accuracy_stm
  ),
  file.path(out_dir_stm, "accuracy_summary_STM.csv"),
  row.names = FALSE
)

# Check saved files
list.files(out_dir_stm)

# ==========================================
# STEP 7: COMPARE BOTH MODELS
# ==========================================

model_comparison <- data.frame(
  Model = c("BAP", "EVI-STM"),
  Predictors = c(10, 9),
  Training_samples = c(315, 315),
  Validation_samples = c(101, 101),
  Overall_accuracy = c(
    overall_accuracy * 100,
    overall_accuracy_stm
  )
)

# Calculate difference
accuracy_difference <- (
  overall_accuracy - overall_accuracy_stm * 0 +
    0
)

# Display comparison
model_comparison

# Save comparison
write.csv(
  model_comparison,
  "output/model_comparison.csv",
  row.names = FALSE
)

barplot(
  model_comparison$Overall_accuracy,
  names.arg = model_comparison$Model,
  ylim = c(0, 100),
  col = c("steelblue", "darkseagreen"),
  main = "BAP vs EVI-STM Classification",
  ylab = "Overall accuracy (%)"
)

