# final project ----
# knn fit appx ----

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(tictoc)
library(here)
library(future)

# Handle conflicts
tidymodels_prefer()

# load resamples ----
load(here("data/fraud_fold_upsample_refined.rda"))

# load recipe ----
load(here("recipes/recipe_knn_appx.rda"))

# parallel processing ----
num_cores <- parallel::detectCores(logical= TRUE)
plan(multisession, workers = num_cores - 2)

# NN Model ----

# model specifications ----
nn_spec <- nearest_neighbor(neighbors = tune()) |>
  set_engine("kknn") |>
  set_mode("classification")

# define workflows ----
nn_wflow <- 
  workflow() |>
  add_model(nn_spec) |>
  add_recipe(recipe_knn_appx)

# hyperparameter tuning values ----

# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(nn_spec)

# set hyperparameter ranges
nn_params <- hardhat::extract_parameter_set_dials(nn_spec) 

# build tuning grid
nn_grid <- grid_regular(nn_params, levels = 20)

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# set seed
set.seed(888888882)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("KNN_appx") # start clock

knn_tune_appx <- 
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

tictoc_nn <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(knn_tune_appx,
     tictoc_nn, 
     file = here("results/knn_tune_appx.rda")
)
