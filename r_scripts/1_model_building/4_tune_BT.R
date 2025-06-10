# final project ----
# bt tune ----

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(tictoc)
library(here)
library(future)

# Handle conflicts
tidymodels_prefer()

# parallel processing ----
num_cores <- parallel::detectCores(logical= TRUE)
plan(multisession, workers = num_cores - 2)

# load resamples ----
load(here("data/fraud_fold_upsample.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_tree.rda"))


# BT Model ----

# model specifications ----
bt_spec <- boost_tree(
  trees = tune(),
  mtry = tune(),
  min_n = tune(),
  learn_rate = tune()
) |>
  set_engine("xgboost") |>
  set_mode("classification")


# define workflows ----
bt_wflow <- 
  workflow() |>
  add_model(bt_spec) |>
  add_recipe(recipe_rf_tree)

# hyperparameter tuning values ----

# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(bt_spec)

# set hyperparameter ranges
bt_params <- hardhat::extract_parameter_set_dials(bt_spec) |>
  update(learn_rate = learn_rate(c(-5, -0.2)),
         mtry = mtry(c(1, 10)),
         trees = trees(c(100, 2000)))

# build tuning grid
bt_grid <- grid_regular(bt_params, levels = 5)

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# set seed
set.seed(1053)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("BT") # start clock

bt_tuned <- 
  bt_wflow |> 
  tune_grid(
    fraud_fold_upsample, 
    grid = bt_grid, 
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_bt <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(bt_tuned,
     tictoc_bt, 
     file = here("results/bt_tune.rda")
)
