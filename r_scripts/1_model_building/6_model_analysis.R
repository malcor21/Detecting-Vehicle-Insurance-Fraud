# Stat 301-3 Final Project  ----
# Step 6: Comparative model analysis

# load packages ----
library(tidyverse)
library(tidymodels)
library(here)

# handle common conflicts
tidymodels_prefer()

# load result objects ----
paths <- list.files(
  path = here("results/"), 
  full.names = TRUE,
  pattern = "null_fit|tune"
)
for (path in paths){
  load(path)
}

# initial results ----# can add future tuning objects to this or create new objects
initial_results <-
  as_workflow_set(
    null = null_fit,
    en = en_tuned,
    knn = nn_tuned,
    bt = bt_tuned
  )

# initial autoplot
initial_autoplot <- initial_results %>% 
  autoplot(metric = "roc_auc") +
  labs(
    y = "ROC AUC",
    color = "Model",
    title = "Fraud Models Ranked, by Workflow"
  ) +
  guides(shape = "none")

# saving initial autoplot
ggsave(initial_autoplot, filename = here("figures/initial_autoplot.jpg"))

# initial results table
initial_results_table <- initial_results %>% 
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
  relocate(model, mean_roc_auc, std_err)

# saving initial results table ----
save(initial_results_table, file = here("results/initial_results_table.rda"))

# best hyperparameters
show_best(bt_tuned, metric = "roc_auc")

# en tuning results ----
en_tuned %>% 
  autoplot(metric = "roc_auc")
# higher mixture is worse, but only marginally for best models
# lowest penalty is best

# knn tuning results ----
nn_tuned %>% 
  autoplot(metric = "roc_auc")
# peaks at 5

# bt tuning results ----
bt_tuned_autoplot <- bt_tuned %>% 
  autoplot(metric = "roc_auc")
# learn_rate: strictly improves performance
# trees: generally improves performance ,though diminishing past 575
# min_n: smaller (2) is ideal
# mtry: strictly improves performance, but diminishing returns towardend

# saving bt tuned autoplot
ggsave(bt_tuned_autoplot, filename = here("figures/bt_tuned_autoplot.jpg"))
