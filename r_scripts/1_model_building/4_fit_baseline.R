# final project baseline fitting ----
# baseline fit ----

# Load package(s) ----
library(tidyverse)
library(tidymodels)
library(tictoc)
library(here)
library(doMC)

# Handle conflicts
tidymodels_prefer()

# parallel processing ----
registerDoMC(10)

# load resamples ----
load(here("data/fraud_fold_upsample.rda"))

# load preprocessing/recipe ----
load(here("recipes/recipe_rf_normal.rda"))


# Null Model ----

# model specifications ----
null_spec <- 
  null_model() |> 
  set_engine("parsnip") |> 
  set_mode("classification") 

# define workflows ----
null_wflow <- 
  workflow() |>
  add_model(null_spec) |>
  add_recipe(recipe_rf_normal)

# fit workflows/models ----
keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)

# tune/fit workflow/model ----
tic.clearlog() # clear log
tic("null") # start clock

null_fit <- null_wflow |>
  fit_resamples(resamples = fraud_fold_upsample, control = keep_pred)

toc(log = TRUE)

# Extract runtime info
time_log <- tic.log(format = FALSE)

tictoc_null <- tibble(
  model = time_log[[1]]$msg,
  start_time = time_log[[1]]$tic,
  end_time = time_log[[1]]$toc,
  runtime = end_time - start_time
)

# write out results (fitted/trained workflows) ----

save(null_fit,
     tictoc_null, 
     file = here("results/null_fit.rda")
)

# # Naive Bayes ----
# 
# # model specifications ----
# nbayes_spec <- 
#   naive_Bayes() |> 
#   set_engine("klaR") |> 
#   set_mode("classification") 
# 
# # define workflows ----
# nbayes_wflow <- 
#   workflow() |>
#   add_model(nbayes_spec) |>
#   add_recipe(recipe_rf_normal)
# 
# # fit workflows/models ----
# keep_pred <- control_resamples(save_pred = FALSE, save_workflow = TRUE)
# 
# # tune/fit workflow/model ----
# tic.clearlog() # clear log
# tic("nbayes") # start clock
# 
# nbayes_fit <- nbayes_wflow |>
#   fit_resamples(resamples = fraud_fold_upsampled, control = keep_pred)
# 
# toc(log = TRUE)
# 
# # Extract runtime info
# time_log <- tic.log(format = FALSE)
# 
# tictoc_nbayes <- tibble(
#   model = time_log[[1]]$msg,
#   start_time = time_log[[1]]$tic,
#   end_time = time_log[[1]]$toc,
#   runtime = end_time - start_time
# )
# 
# # write out results (fitted/trained workflows) ----
# 
# save(nbayes_fit,
#      tictoc_nbayes, 
#      file = here("results/nbayes_fit.rda")
# )

