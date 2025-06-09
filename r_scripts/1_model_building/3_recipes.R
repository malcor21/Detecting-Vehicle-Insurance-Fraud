# Final Project ----
# Create recipes for tuning and fitting ----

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
# get important variables from selection
var_select_fit_rf <- var_select_fit_rf |> vip::vi() |> slice_head(n = 20)

important_vars <- var_select_fit_rf |> 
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
var_keep <- intersect(important_vars_clean, names(fraud_training))

# tree version (rf, bt. Can also use for baseline) ----
recipe_rf_tree <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
  step_select(all_of(!!(var_keep)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |>
  step_nzv(all_numeric_predictors())

# linear version (en, mars) ----
recipe_rf_linear <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
  step_select(all_of(!!(var_keep)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |> 
  step_interact(~ all_numeric_predictors()*all_numeric_predictors()) |> 
  step_nzv(all_predictors()) |>  
  step_normalize(all_predictors()) |>  
  step_pca(all_numeric_predictors(), num_comp = tune())

# knn version (knn) ----
recipe_rf_knn <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
  step_select(all_of(!!(var_keep)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |>
  step_nzv(all_numeric_predictors()) |>
  step_normalize(all_numeric_predictors())

# all-steps version (svm, mlp/neural) ----
recipe_rf_all <- recipe(fraud_found_p ~ ., data = fraud_training) |> 
  step_select(all_of(!!(var_keep)), fraud_found_p, skip = TRUE) |> 
  step_other(all_nominal_predictors(), threshold = 0.05) |>
  step_dummy(all_nominal_predictors(), one_hot = TRUE) |> 
  step_nzv(all_predictors()) |>  
  step_normalize(all_predictors()) |>  
  step_pca(all_numeric_predictors(), num_comp = tune()) |> 
  step_normalize(all_predictors())

# check recipes
recipe_rf_tree |> 
  prep() |> 
  bake(new_data = NULL)

recipe_rf_knn |> 
  prep() |> 
  bake(new_data = NULL)

# write/save recipe
save(recipe_rf_tree, file = here("recipes/recipe_rf_tree.rda"))
save(recipe_rf_linear, file = here("recipes/recipe_rf_linear.rda"))
save(recipe_rf_knn, file = here("recipes/recipe_rf_knn.rda"))
save(recipe_rf_all, file = here("recipes/recipe_rf_all.rda"))
