# final project ----
# tune random forest (refined) ----

# load packages ----
library(here)
library(tidyverse)
library(tidymodels)
library(tictoc)
library(doParallel)
library(doMC)

# resolve conflicts
tidymodels_prefer()

# load resamples ----
load(here("data/fraud_fold_upsample_refined.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_tree_refined.rda"))


# RF model ----

# model specifications ----
rf_spec <- rand_forest(
  trees = tune(), 
  min_n = tune(), 
  mtry = tune()
  ) |> 
  set_engine("ranger") |> 
  set_mode("classification")

# define workflows ----
rf_wflow <- workflow() |> 
  add_model(rf_spec) |> 
  add_recipe(recipe_rf_tree_refined) 

# hyperparameter tuning values ----

# extract ranges for hyperparameters
rf_params <- hardhat::extract_parameter_set_dials(rf_spec) |> 
  update(mtry = mtry(range = c(10,25)), 
         trees = trees(c(1000,3000)),
         min_n = min_n(c(2,11))
  )

# build tuning grid
rf_grid <- grid_regular(rf_params, levels = 5)

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# set seed
set.seed(1018)

# parallel processing ----

registerDoMC(9)

# tune workflows/models ----
tic.clearlog() # clear log
tic("RF") # start clock

rf_tune_refined <- 
  rf_wflow |> 
  tune_grid(
    fraud_fold_upsample_refined, 
    grid = rf_grid, 
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE)


# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_rf <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(rf_tune_refined,
     tictoc_rf, 
     file = here("results/rf_tune_refined.rda")
)

