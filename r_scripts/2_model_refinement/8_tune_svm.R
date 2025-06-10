# final project ----
# tune svm rbf ...

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(here)
library(tictoc)
library(doMC)

# parallel processing ----
registerDoMC(10)

# load resamples ----
load(here("data/fraud_fold_upsample_refined.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_all_refined.rda"))

# SVM RBF model ----

# model specifications ----
svm_rbf_spec <-
  svm_rbf(
    cost = tune(), 
    rbf_sigma = tune()
  ) %>%
  set_engine('kernlab') %>%
  set_mode('classification')

# define workflows ----
svm_rbf_wflow <- 
  workflow() |> 
  add_model(svm_rbf_spec) |> 
  add_recipe(recipe_rf_all_refined)

# hyperparameter tuning values ----

# check ranges for hyperparameters
# hardhat::extract_parameter_set_dials(svm_rbf_spec)

# set hyperparameter ranges
model_params <- extract_parameter_set_dials(svm_rbf_spec) |> 
  update(
    cost = cost(),
    rbf_sigma = rbf_sigma()
  )

recipe_params <- extract_parameter_set_dials(recipe_rf_all_refined) |> 
  update(
    num_comp = num_comp(c(8,12))
  )

grid_params <- model_params |> 
  bind_rows(recipe_params)

# define grid
svm_rbf_grid <- grid_space_filling(grid_params, size = 200)

# fit workflow/model ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("SVM RBF") # start clock

svm_rbf_tune_refined <- svm_rbf_wflow |> 
  tune_grid(
    resamples = fraud_fold_upsample_refined,
    grid = svm_rbf_grid,
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE) # stop clock

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_svm_rbf <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows & runtime info) ----
save(
  svm_rbf_tune_refined, 
  tictoc_svm_rbf,
  file = here("results/svm_rbf_tune_refined.rda")
)

