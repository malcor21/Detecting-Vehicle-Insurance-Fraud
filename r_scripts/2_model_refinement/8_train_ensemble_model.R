# final project ----
# Train ensemble model

# Load package(s) ----
library(tidymodels)
library(tidyverse)
library(here)
library(stacks)
library(doMC)

# resolve conflicts
tidymodels_prefer()

# parallel processing ----
registerDoMC(10)

# Load candidate model info ----
load(here("results/svm_rbf_tune_refined.rda"))
load(here("results/rf_tune_refined.rda"))
load(here("results/bt_tune_refined.rda"))
load(here("results/knn_tune_refined.rda"))

# Create data stack ----
data_stack_refined <- stacks() |>
  add_candidates(bt_tuned_refined) |>
  add_candidates(rf_tune_refined) |>
  add_candidates(knn_tune_refined) |>
  add_candidates(svm_rbf_tune_refined) 
  
# Fit the stack ----
# penalty values for blending (set penalty argument when blending)
blend_penalty <- c(10^(-6:-1), 0.5, 1, 1.5, 2)

#high penality = fewer, lower = higher members
# Blend predictions (tuning step, set seed)
set.seed(457488)
stack_blend_refined <- data_stack_refined |>
  blend_predictions(penalty = blend_penalty)

# Save blended model stack for reproducibility & easy reference
save(stack_blend_refined, file = here("results/stack_blend_refined.rda"))

# fit to training set ----
model_stack_refined <- stack_blend_refined |>
  fit_members()


# Save trained ensemble model for reproducibility & easy reference
save(model_stack_refined, file = here("results/model_stack_refined.rda"))
