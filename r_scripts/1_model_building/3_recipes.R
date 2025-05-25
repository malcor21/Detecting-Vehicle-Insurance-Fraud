# Data cleaning

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_training.rda"))
load(here("results/var_select_fit_rf.rda"))

# create recipes
recipe_basic <- recipe(fraud_found_p ~., data = fraud_training) |>
  step_rm(policy_number, year) |>
  step_novel(all_nominal_predictors(), new_level = ".new_unseen") |>
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors()) |>
  step_nzv(all_numeric_predictors()) |>
  step_normalize(all_numeric_predictors())

save(
  recipe_basic,
  file = here("recipes/recipe_basic.rda")
)

# tree recipe

recipe_basic_tree <- recipe(fraud_found_p ~., data = fraud_training) |>
  step_rm(policy_number, year) |>
  step_novel(all_nominal_predictors(), new_level = ".new_unseen") |>
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |>
  step_nzv(all_numeric_predictors()) |>
  step_normalize(all_numeric_predictors())

save(
  recipe_basic_tree,
  file = here("recipes/recipe_basic_tree.rda")
)

# Random Forest Variable Selection Recipe ----


