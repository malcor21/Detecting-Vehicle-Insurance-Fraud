# final project ----
# knn fit refined ----

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(tictoc)
library(here)
library(doMC)

# Handle conflicts
tidymodels_prefer()

# parallel processing ----
registerDoMC(10)

# load resamples ----
load(here("data/fraud_fold_upsample_refined.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_knn_refined.rda"))


# NN Model ----

# model specifications ----
nn_spec <- nearest_neighbor(neighbors = tune()) |>
  set_engine("kknn") |>
  set_mode("classification")

# define workflows ----
nn_wflow <- 
  workflow() |>
  add_model(nn_spec) |>
  add_recipe(recipe_rf_knn_refined)

# hyperparameter tuning values ----

# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(nn_spec)

# set hyperparameter ranges
nn_params <- hardhat::extract_parameter_set_dials(nn_spec) 

# build tuning grid
nn_grid <- grid_regular(nn_params, levels = 10)

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# set seed
set.seed(1023)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("KNN") # start clock

knn_tune_refined <- 
  nn_wflow |> 
  tune_grid(
    fraud_fold_upsample_refined, 
    grid = nn_grid, 
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_knn <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(knn_tune_refined,
     tictoc_knn, 
     file = here("results/knn_tune_refined.rda")
)
