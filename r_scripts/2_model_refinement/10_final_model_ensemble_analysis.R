# Assess trained ensemble model

# Load package(s) ----
library(tidymodels)
library(tidyverse)
library(here)
library(stacks)

# handle common conflicts
tidymodels_prefer()

# Load testing data
load(here("data/fraud_testing.rda"))

# Load trained ensemble model info
load(here("results/model_stack_refined.rda"))


# Assess trained ensemble model

fraud_testing |>
  bind_cols(predict(model_stack_refined, fraud_testing, type = "prob")) |>
  select(fraud_found_p, .pred_0) |>
  roc_auc(fraud_found_p, .pred_0)



member_predict <- fraud_testing |>
  select(fraud_found_p) |>
  bind_cols(
    predict(
      model_stack_refined,
      fraud_testing,
      members = TRUE,
      type = "prob"
    )
  ) |>
  rename("ensemble" = .pred_0)

member_predict |>
  pivot_longer(
    cols = -fraud_found_p,
    names_to = "members",
    values_to = "pred"
  ) |>
  mutate(
    pred = as.numeric(pred)
  ) |>
  summarize(roc_auc = roc_auc_vec(fraud_found_p, pred),
            .by = members) |>
  arrange(desc(roc_auc)) |>
  filter(roc_auc > 0.5)

# regular predicitons 

preds <- fraud_testing |>
  bind_cols(predict(model_stack_refined, fraud_testing)) |>
  select(fraud_found_p, .pred_class)


preds |>
  accuracy(fraud_found_p, .pred_class)

preds |>
  conf_mat(fraud_found_p, .pred_class)


