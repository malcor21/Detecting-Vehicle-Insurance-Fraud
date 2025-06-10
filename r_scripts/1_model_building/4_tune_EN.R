# final project ----
# en tune ----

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


# EN Model ----

# model specifications ----
en_spec <- 
  logistic_reg(penalty=tune(), mixture = tune()) |>
  set_engine("glmnet") |>
  set_mode("classification")

# define workflows ----
en_wflow <- 
  workflow() |>
  add_model(en_spec) |>
  add_recipe(recipe_rf_linear)

# hyperparameter tuning values ----

# check ranges for hyperparameters
hardhat::extract_parameter_set_dials(en_spec)

# set hyperparameter ranges
en_params <- hardhat::extract_parameter_set_dials(en_spec) |>
  update(penalty = penalty(c(-3, 0)), 
         mixture = mixture(c(0, 1))
  ) 

recipe_params <- extract_parameter_set_dials(recipe_rf_linear) |> 
  update(
    num_comp = num_comp(c(2,10))
  )

grid_params <- en_params |> 
  bind_rows(recipe_params)

# build tuning grid
en_grid <- grid_regular(grid_params, levels = c(penalty = 8, mixture = 8, num_comp = 4))

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("EN") # start clock

en_tuned <- 
  en_wflow |> 
  tune_grid(
    fraud_fold_upsample, 
    grid = en_grid, 
    control = stacks::control_stack_grid(),
    metrics = metric_set(roc_auc)
  )

toc(log = TRUE)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_en <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(en_tuned,
     tictoc_en, 
     file = here("results/en_tune.rda")
)

