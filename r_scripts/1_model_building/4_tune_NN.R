# final project ----
# Single layer neural net tuning ----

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
load(here("data/fraud_fold_upsample.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_all.rda"))

# NN model ----

# model specifications ----
nn_spec <- 
  mlp(
    mode = "classification",
    hidden_units = tune(),
    penalty = tune()
  ) |> 
  set_engine("nnet")

# define workflow ----
nn_wflow <- workflow() |> 
  add_model(nn_spec) |> 
  add_recipe(recipe_rf_all)

# hyperparameter tuning values ----
# check ranges for hyperparameters
# hardhat::extract_parameter_set_dials(nn_spec)

model_params <- extract_parameter_set_dials(nn_spec) |> 
  update(
    hidden_units = hidden_units(),
    penalty = penalty()
  )

recipe_params <- extract_parameter_set_dials(recipe_rf_all) |> 
  update(
    num_comp = num_comp(c(2,10))
  )

grid_params <- model_params |> 
  bind_rows(recipe_params)

# define grid
nn_grid <- grid_space_filling(grid_params, size = 200)

# fit workflow/model ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("NN") # start clock

nn_tune <- nn_wflow |> 
  tune_grid(
    resamples = fraud_fold_upsample,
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

# write out results (fitted/trained workflows & runtime info) ----
save(
  nn_tune, 
  tictoc_nn,
  file = here("results/nn_tune.rda")
)

