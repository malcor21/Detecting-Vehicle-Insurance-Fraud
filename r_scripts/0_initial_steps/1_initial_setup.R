# Data cleaning

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)
library(themis)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_oracle.rda"))

# setting seed
set.seed(5020)

fraud_oracle %>% 
  count(fraud_found_p)

# Ratio of fraud values
14208 / 892
# ratio is 15.9

# Downsample to 10:1 ----
fraud_positive <- fraud_oracle %>% 
  filter(fraud_found_p == 1)

fraud_negative <- fraud_oracle %>% 
  filter(fraud_found_p == 0) %>% 
  slice_sample(n = 8920)

fraud_small <- bind_rows(fraud_positive, fraud_negative)

fraud_small %>% 
  count(fraud_found_p)

# initial split ----
fraud_split <- fraud_small %>% 
  initial_split(
    prop = 0.8,
    strata = fraud_found_p
  )

fraud_training <- fraud_split %>% 
  training()

fraud_testing <- fraud_split %>% 
  testing()

nrow(fraud_training)
fraud_training %>% 
  count(fraud_found_p)
nrow(fraud_testing)

# reasmpling folds (not upsampled) ----
fraud_fold <- fraud_training %>% 
  vfold_cv(
    v = 5,
    repeats = 3,
    strata = fraud_found_p
  )

save(fraud_training, file = here("data/fraud_training.rda"))
save(fraud_testing, file = here("data/fraud_testing.rda"))
save(fraud_fold, file = here("data/fraud_fold.rda")) # NOT upsampled

# Task 5 ----
recipe_upsample <- recipe(fraud_found_p ~ ., fraud_training) %>% 
  step_upsample(fraud_found_p, over_ratio = 0.33) 

fraud_upsample <- recipe_upsample %>% 
  prep() %>% 
  bake(new_data = NULL)

fraud_upsample %>% 
  count(fraud_found_p)

fraud_fold_upsample <- fraud_upsample %>% 
  vfold_cv(
    v = 5,
    repeats = 3,
    strata = fraud_found_p
  )

save(fraud_upsample, file = here("data/fraud_upsample.rda"))
save(fraud_fold_upsample, file = here("data/fraud_fold_upsample.rda"))
