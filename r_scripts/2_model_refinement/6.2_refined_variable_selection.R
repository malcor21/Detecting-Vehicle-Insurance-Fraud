# Final Project ----
# Variable selection using random forest (refinement)

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(here)
library(tictoc)
library(doParallel)

# handle common conflicts
tidymodels_prefer()

# load data ----
load(here("data/fraud_upsample.rda"))
load(here("data/fraud_training.rda"))

# create resamples/folds ----
set.seed(25)

rf_folds <- fraud_upsample |> 
  vfold_cv(v = 5, repeats = 3, strata = fraud_found_p)

# basic recipe ----
recipe_basic <- recipe(fraud_found_p ~., data = fraud_training) |>
  step_rm(policy_number, year) |>
  step_mutate(
    week_of_month = factor(if_else(week_of_month == 4 | week_of_month == 5, "4_or_5", "1_2_or_3"))
  ) |> 
  step_mutate(
    policy_type = factor(if_else(policy_type %in% c("Sport - Collision", "Utility - All Perils"), "other_high_fraud", policy_type))
  ) |> 
  step_mutate(
    month = factor(if_else(
      month %in% c("Apr", "Aug", "Feb", "Mar", "Sep"), "high_fraud_month", "low_fraud_month")
      )
  ) |> 
  step_mutate(
    make = factor(case_when(
      make %in% c("Dodge", "Nisson", "VW") ~ "other_low_fraud",
      make %in% c("BMW", "Mercedes", "Saab", "Saturn", "Mercury") ~ "other_high_fraud",
      .default = make
    ))
  ) |> 
  step_mutate(age_of_vehicle = factor(if_else(age_of_vehicle %in% c("2 years", "new", "3 years", "4 years"), "4 or fewer", age_of_vehicle))) |> 
  step_mutate(number_of_cars = factor(if_else(number_of_cars %in% c("3 to 4", "5 to 8", "more than 8"), "3 or more", age_of_vehicle))) |> 
  step_novel(all_nominal_predictors(), new_level = ".new_unseen") |>
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |>
  step_nzv(all_numeric_predictors())

# check recipe
#recipe_basic |> 
#  prep() |> 
#  bake(new_data = NULL)

# model specifications ----
rf_mod <- 
  rand_forest(
    mtry = tune(),
    min_n = tune(),
    trees = tune()
  ) |> 
  set_engine("ranger", importance = "impurity") |> 
  set_mode("classification")

# define workflows ----
rf_wflow <-
  workflow() |> 
  add_model(rf_mod) |> 
  add_recipe(recipe_basic)

# hyperparameter tuning values ----
rf_params <- extract_parameter_set_dials(rf_mod) |> 
  update(
    mtry = mtry(c(1,20))
  )

# build tuning grid
rf_grid <- grid_regular(rf_params, levels = 5)

# parallel processing ----
num_cores <- parallel::detectCores(logical = FALSE)

# creating cluster object
cl <- makePSOCKcluster(num_cores - 2)
registerDoParallel(cl)

# fit workflow/model ----
tic.clearlog() # clear log
tic("RF_var_select") # start clock

rf_tuned <- 
  rf_wflow |> 
  tune_grid(
    resamples = rf_folds,
    grid = rf_grid,
    metrics = metric_set(roc_auc),
    control = control_grid(save_workflow = TRUE)
  )

toc(log = TRUE)

# ending cluster object
stopCluster(cl)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_bt <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# extract best model (optimal tuning parameters)
optimal_wflow <- extract_workflow(rf_tuned) |> 
  finalize_workflow(select_best(rf_tuned, metric = "roc_auc"))

# fit best model/results
var_select_fit_rf_refine <- fit(optimal_wflow, fraud_upsample)

# look at vars
var_select_fit_rf_refine |> vip::vi() |> View()

# write out variable selection results ----
save(var_select_fit_rf_refine, file = here("results/var_select_fit_rf_refine.rda"))
