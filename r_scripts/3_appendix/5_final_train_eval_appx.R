# Assess trained appx model

# Load package(s) ----
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# Load training data
load(here("data/fraud_training.rda"))

# Load testing data
load(here("data/fraud_testing.rda"))

# Load trained ensemble model info
load(here("results/knn_tune_appx.rda"))

# initial assessment ----
knn_tune_appx |> 
  autoplot()

knn_tune_appx |> 
  collect_metrics() |> 
  arrange(desc(mean))

# model fitting ----

knn_appx <- knn_tune_appx %>% 
  collect_metrics() %>% 
  filter(.config == "Preprocessor1_Model05", .metric == "roc_auc")

wflow_knn_appx <- knn_tune_appx %>%  
  extract_workflow() %>% 
  finalize_workflow(knn_appx)

# fitting rf model
knn_appx_fit <- fit(wflow_knn_appx, fraud_training)

# predict function
knn_appx_predict <- predict(knn_appx_fit, new_data = fraud_testing)

knn_appx_predict <- fraud_testing |> 
  select(fraud_found_p) |> 
  bind_cols(knn_appx_predict)

# evaluate prediction ----
accuracy(knn_appx_predict, truth = fraud_found_p, estimate = .pred_class)

conf_mat(knn_appx_predict, truth = fraud_found_p, estimate = .pred_class)

# prob predict function
knn_appx_predict_prob <- predict(knn_appx_fit, new_data = fraud_testing, type = "prob")

knn_appx_predict_prob <- 
  bind_cols(knn_appx_predict) |> 
  bind_cols(knn_appx_predict_prob)

roc_curve(knn_appx_predict_prob, fraud_found_p, .pred_1) |> 
  autoplot()

roc_auc(knn_appx_predict_prob, fraud_found_p, .pred_1)
