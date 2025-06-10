# Final Project ----
# Create Resamples for Model Refinement Phase ----

# load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load upsampled data ----
load(here("data/fraud_upsample.rda"))

# create resamples ----
set.seed(998)

fraud_fold_upsample_refined <- fraud_upsample %>% 
  vfold_cv(
    v = 5,
    repeats = 3,
    strata = fraud_found_p
  )

# save resamples ----
save(fraud_fold_upsample_refined, file = here("data/fraud_fold_upsample_refined.rda"))
