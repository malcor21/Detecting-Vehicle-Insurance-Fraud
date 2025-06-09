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

# Random Forest Variable Selection Recipe ----
# get important variables from selection
var_select_fit_rf_refine <- var_select_fit_rf__refine |> vip::vi() |> slice_head(n = 20)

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
var_keep_refine <- intersect(important_vars_clean, names(fraud_training))