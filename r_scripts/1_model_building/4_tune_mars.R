# final project ----
# tune mars ----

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
load(here("recipes/recipe_rf_linear.rda"))

# MARS model ----

# model specifications ----
mars_spec <- mars(
  mode = "classification",
  num_terms = tune(),
  prod_degree = tune()
) |> 
  set_engine("earth")

# define workflow ----
mars_wflow <- workflow() |> 
  add_model(mars_spec) |> 
  add_recipe(recipe_rf_linear)

# hyperparameter tuning values ----
# check ranges for hyperparameters
# hardhat::extract_parameter_set_dials(mars_spec)

model_params <- extract_parameter_set_dials(mars_spec) |> 
  update(
    num_terms = num_terms(c(1,5)),
    prod_degree = prod_degree()
  )

recipe_params <- extract_parameter_set_dials(recipe_rf_linear) |> 
  update(
    num_comp = num_comp(c(2,10))
  )

grid_params <- model_params |> 
  bind_rows(recipe_params)

# define grid
mars_grid <- grid_regular(grid_params, levels = 5)

# fit workflow/model ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("MARS") # start clock

set.seed(12346)

mars_tune <- mars_wflow |> 
  tune_grid(
    resamples = fraud_fold_upsample,
    grid = mars_grid,
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_mars <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows & runtime info) ----
save(
  mars_tune, 
  tictoc_mars,
  file = here("results/mars_tune.rda")
)

