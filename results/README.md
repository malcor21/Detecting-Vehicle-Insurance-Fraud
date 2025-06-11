## Overview

This subdirectory contains tuned results as well as variable selection and 
table objects.

## Files


- `bt_tune.rda`: Boosted Tree model tuned
- `en_tune.rda`: EN model tuned 
- `initial_results_table.rda`: Table showing initial results of models based on roc_auc
- `knn_tune_appx.rda`: appx KNN model tuned
- `knn_tune.rda`: KNN model tuned
- `mars_tune.rda`: MARS model tuned
- `model_stack_refined.rda`: refined ensemble model stack
- `nn_tuned.rda`: neural network tuned
- `null_fit.rda`: Null model fit (baseline)
- `rf_tuned.rda`: neural network tuned
- `stack_blend_refined.rda`: blended ensemble model stack for refining step
- `svm_rbf_tune.rda`: radial svm tuned
- `var_select_fit_rf.rda`: RF results for variable selection used in the recipes

Note that `_refined` objects correspond to the model refinement step version
of model tuning results.
