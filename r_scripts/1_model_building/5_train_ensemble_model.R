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
paths <- list.files(
  path = here("results/"), 
  full.names = TRUE,
  pattern = "null_fit|tune"
)
for (path in paths){
  load(path)
}

# Create data stack ----
data_stack <- stacks() |>
  add_candidates(bt_tuned) |>
  add_candidates(en_tuned) |>
  add_candidates(knn_tune) |>
  add_candidates(rf_tune) |>
  add_candidates(mars_tune) |>
  add_candidates(svm_rbf_tune) |>
  add_candidates(nn_tune) 
  
# Fit the stack ----
# penalty values for blending (set penalty argument when blending)
blend_penalty <- c(10^(-6:-1), 0.5, 1, 1.5, 2)

#high penality = fewer, lower = higher members
# Blend predictions (tuning step, set seed)
set.seed(482908)
stack_blend <- data_stack |>
  blend_predictions(penalty = blend_penalty)

# Save blended model stack for reproducibility & easy reference
save(stack_blend, file = here("results/stack_blend.rda"))

# fit to training set ----
model_stack <- stack_blend |>
  fit_members()


# Save trained ensemble model for reproducibility & easy reference
save(model_stack, file = here("results/model_stack.rda"))
