# Data cleaning

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_training.rda"))

# load in recipe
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

