# Stat 301-3 Final Project  ----
# Step 6: Comparative model analysis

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
  pattern = "null_fit|tune"
)

# exclude objects from refinement phase
paths <- paths[!grepl("_refined$", paths)]

for (path in paths){
  load(path)
}

load(here("results/stack_blend.rda"))
load(here("results/model_stack.rda"))

# initial results ----# can add future tuning objects to this or create new objects
initial_results <-
  as_workflow_set(
    null = null_fit,
    en = en_tuned,
    knn = knn_tune,
    bt = bt_tuned,
    mars = mars_tune,
    svm = svm_rbf_tune,
    nn = nn_tune, 
    rf = rf_tune
  )

initial_runtimes <- tictoc_rf |> 
  bind_rows(tictoc_bt, tictoc_knn, tictoc_svm_rbf, tictoc_nn, 
            tictoc_en, tictoc_mars, tictoc_null) |> 
  select(`Runtime (in seconds)` = runtime)

# initial autoplot
initial_autoplot <- initial_results %>% 
  autoplot(metric = "roc_auc") +
  labs(
    y = "ROC AUC",
    color = "Model",
    title = "Fraud Models Ranked, by Workflow"
  ) +
  guides(shape = "none")

initial_autoplot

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
  relocate(model, mean_roc_auc, std_err) |> 
  bind_cols(initial_runtimes)

initial_results_table

`# saving initial results table ----
save(initial_results_table, file = here("results/initial_results_table.rda"))

# best hyperparameters
show_best(bt_tuned, metric = "roc_auc")

# en tuning results ----
en_tuned %>% 
  autoplot(metric = "roc_auc")
# higher mixture is worse, but only marginally for best models
# lowest penalty is best

# knn tuning results ----
knn_tune %>% 
  autoplot(metric = "roc_auc")
# peaks at 5

# bt tuning results ----
bt_tuned_autoplot <- bt_tuned %>% 
  autoplot(metric = "roc_auc")

autoplot(bt_tuned)
# trees: increases ROC AUC towards max (2000), though diminishing returns. search (600, 2400)
# mtry: increases roc_auc, but diminishing past 5 or so. Test (5, 15) maybe
# min_n: seems to decrease roc auc. search smaller range (2, 20)
# learn rate: increasing helps a lot. Extend range past default

bt_tuned |> 
  collect_metrics() |> 
  arrange(desc(mean)) |> 
  view()

# saving bt tuned autoplot
ggsave(bt_tuned_autoplot, filename = here("figures/bt_tuned_autoplot.jpg"))

# rf tuning results ----
rf_tune %>% 
  autoplot(metric = "roc_auc")
# trees: 2000 generally best but results are VERY minimal. Maybe worth bumping up a LITTLE
# mtry strictly increases but diminishing, especially with low min_n. Worth bumping up to 10-20 range
# min_n = 2 strictly best

# mars tuning results ----
mars_tune %>% 
  autoplot(metric = "roc_auc")
# Degree of interaction: 1 appears better than 2 by a tiny margin
# Model terms: 5 is best. Strict increase. 
# Components: After 2, almost identical. No real pattern.

# svm tuning results ----
svm_rbf_tune %>% 
  autoplot(metric = "roc_auc")
# General trends:
# Components, strict increase but variable and diminishing
# Cost: No correlation
# RBF: Close to 0 appears best on average

# NN tuning results ----
nn_tune %>% 
  autoplot(metric = "roc_auc")
# Components: slight increase as 10 is approached, diminishing
# Hidden units: Increase as 10 is approached
# Revularization: No discernable trend

#Ensemble

stack_blend |>
  blend_predictions(penalty = blend_penalty)

autoplot(stack_blend)

autoplot(stack_blend, type = "weights") 
