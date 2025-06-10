# Final Project ----
# Create recipes for tuning and fitting refined models ----

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_training.rda"))
load(here("results/var_select_fit_rf_refine.rda"))

# Random Forest Variable Selection ----
# get important variables from selection
var_select_fit_rf_refine <- var_select_fit_rf_refine |> vip::vi() |> slice_head(n = 20)

important_vars <- var_select_fit_rf_refine |> 
  pull(Variable) |> 
  as_tibble()

# clean the important var names to handle factors
important_vars_clean <- important_vars |> 
  mutate(
    class = if_else(value %in% names(fraud_training),
                    "numeric", "factor"),
    name = if_else(class == "factor",
                   str_remove(value, "_[^_]*$"),
                   value)
    # note: did not handle cases where level has underscore
  ) |> 
  distinct(name, .keep_all = TRUE) |> 
  pull(name)

# check if any levels did not get handled correctly
setdiff(important_vars_clean, names(fraud_training))

# variables to keep
var_keep_refined <- intersect(important_vars_clean, names(fraud_training))

# tree recipe ----
recipe_rf_tree_refined <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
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
  step_select(all_of(!!(var_keep_refined)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |>
  step_nzv(all_numeric_predictors())

# check recipe
recipe_rf_tree_refined |> 
  prep() |> 
  bake(new_data = NULL)

# all-steps version (svm, mlp/neural) ----
recipe_rf_all_refined <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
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
  step_select(all_of(!!(var_keep_refined)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |> 
  step_nzv(all_predictors()) |>  
  step_normalize(all_predictors()) |>  
  step_pca(all_numeric_predictors(), num_comp = tune()) |> 
  step_normalize(all_predictors())

# knn version (knn) ----
recipe_rf_knn_refined <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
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
  step_select(all_of(!!(var_keep_refined)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |> 
  step_nzv(all_predictors()) |>  
  step_normalize(all_predictors()) 


# write/save recipe
save(recipe_rf_tree_refined, file = here("recipes/recipe_rf_tree_refined.rda"))
save(recipe_rf_all_refined, file = here("recipes/recipe_rf_all_refined.rda"))
save(recipe_rf_knn_refined, file = here("recipes/recipe_rf_knn_refined.rda"))
