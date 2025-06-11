# Final Project ----
# Create recipes for tuning and fitting appx model ----

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_training.rda"))

# knn version (knn) ----
recipe_knn_appx <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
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
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |> 
  step_nzv(all_predictors()) |>  
  step_normalize(all_predictors()) 

# check recipe
recipe_knn_appx |> 
  prep() |> 
  bake(new_data = NULL)

# write/save recipe
save(recipe_knn_appx, file = here("recipes/recipe_knn_appx.rda"))
