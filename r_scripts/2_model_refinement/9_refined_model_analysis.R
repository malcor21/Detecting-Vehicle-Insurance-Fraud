# Stat 301-3 Final Project  ----
# Step 9: Comparative model analysis

# load packages ----
library(tidyverse)
library(tidymodels)
library(here)
library(stacks)

# handle common conflicts
tidymodels_prefer()

# load result objects ----
paths <- list.files(
  path = here("results/"), 
  full.names = TRUE,
  pattern = "refine"
)
for (path in paths){
  load(path)
}

load(here("results/stack_blend_refined.rda"))
load(here("results/model_stack_refined.rda"))

# refined results ----# can add future tuning objects to this or create new objects
refined_results <-
  as_workflow_set(
    knn = knn_tune_refined,
    bt = bt_tuned_refined,
    svm = svm_rbf_tune_refined,
    rf = rf_tune_refined
  )

refined_runtimes <- tictoc_rf |> 
  bind_rows(tictoc_bt_refined, tictoc_knn, tictoc_svm_rbf)

# refined autoplot
refined_autoplot <- refined_results %>% 
  autoplot(metric = "roc_auc") +
  labs(
    y = "ROC AUC",
    color = "Model",
    title = "Fraud Models Ranked, by Workflow"
  ) +
  guides(shape = "none")

refined_autoplot

# saving refined autoplot
ggsave(refined_autoplot, filename = here("figures/refined_autoplot.jpg"))

# refined results table
refined_results_table <- refined_results %>% 
  collect_metrics() %>% 
  filter(.metric == "roc_auc") %>% 
  slice_max(mean, by = wflow_id) %>% 
  arrange(desc(mean)) %>% 
  select(-c(wflow_id, .config, preproc, .metric, .estimator)) %>% 
  mutate( #this line is meant to fix the number of digits, but feel free to change/remove
    mean = as.character(signif(mean, digits = 3)),
    std_err = signif(std_err, digits = 3)
  ) %>% 
  rename(
    `mean_roc_auc` = mean,
    `num_models` = n
  ) %>% 
  relocate(model, mean_roc_auc, std_err) |> 
  bind_cols(refined_runtimes)

refined_results_table

`# saving refined results table ----
save(refined_results_table, file = here("results/refined_results_table.rda"))

# best hyperparameters
show_best(bt_tuned, metric = "roc_auc")

# knn tuning results ----
knn_tune_refined %>% 
  autoplot(metric = "roc_auc")
# peaks at 5

# bt tuning results ----
bt_tuned_refined_autoplot <- bt_tuned_refined %>% 
  autoplot(metric = "roc_auc")

autoplot(bt_tuned_refined)
# trees: increases ROC AUC towards max (2000), though diminishing returns. search (600, 2400)
# mtry: increases roc_auc, but diminishing past 5 or so. Test (5, 15) maybe
# min_n: seems to decrease roc auc. search smaller range (2, 20)
# learn rate: increasing helps a lot. Extend range past default

bt_tuned_refined |> 
  collect_metrics() |> 
  arrange(desc(mean)) 

# saving bt tuned autoplot
ggsave(bt_tuned_refined_autoplot, filename = here("figures/bt_tuned_refined_autoplot.jpg"))

# rf tuning results ----
rf_tune_refined %>% 
  autoplot(metric = "roc_auc")
# trees: 2000 generally best but results are VERY minimal. Maybe worth bumping up a LITTLE
# mtry strictly increases but diminishing, especially with low min_n. Worth bumping up to 10-20 range
# min_n = 2 strictly best

# svm tuning results ----
svm_rbf_tune_refined %>% 
  autoplot(metric = "roc_auc")
# General trends:
# Components, strict increase but variable and diminishing
# Cost: No correlation
# RBF: Close to 0 appears best on average

#Ensemble

stack_blend |>
  blend_predictions(penalty = blend_penalty)

autoplot(stack_blend_refined)

autoplot(stack_blend_refined, type = "weights") 
