## Recipes

This folder contains the recipes used to preprocess before the models were fitted

### Drafted Recipes

- `recipe_basic_tree.rda`: Basic recipe for initial tree models
- `recipe_basic.rda`: Basic recipe used for initial models
- `recipe_knn_appx.rda`: No variable selection recipe used for knn appendix model
- `recipe_rf_all.rda`: all-steps model (svm, neural network) recipe with rf variable selection
- `recipe_rf_knn.rda`: knn model recipe with rf variable selection
- `recipe_rf_linear.rda`: linear model recipe with rf variable selection
- `recipe_rf_tree.rda`: tree model recipe with rf variable selection

Note that `_refined` objects correspond to the model refinement step version
of the preprocessing recipe.