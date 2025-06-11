## Datasets

### Data Source

Our final project will utilize the “Vehicle Insurance Claim Fraud Detection” dataset on Kaggle, which was uploaded in 2022 by user Shivam Bansal.[^1] According to the attached discussion page, the dataset was taken from a 2020 Oracle case study. The ultimate source of the dataset is not quite clear from Oracle’s blog[^2] or demo GitHub repository,[^3] but we elect to use it on account of its reputable source and the lack of “red flags” indicating synthetic data.

[^1]: Shivam Bansal (2022), [Vehicle Insurance Claim Fraud Detection](https://www.kaggle.com/datasets/shivamb/vehicle-claim-fraud-detection)

[^2]: Charlie Berger (2020), [A Two-Step Process for Detecting Fraud using Oracle Machine Learning](https://blogs.oracle.com/machinelearning/post/a-two-step-process-for-detecting-fraud-using-oracle-machine-learning)

[^3]: AnalyticsandDataOracleUserCommunity (2021), [Machine Learning/claims](https://github.com/AnalyticsandDataOracleUserCommunity/MachineLearning.git)

### Datasets
- `fraud_training.rda`: Training split, 80% of the dataset
- `fraud_testing.rda`: Testing split, 20% of the dataset
- `fraud_upsample.rda`: Dataset with the fraud cases upsampled 
- `fraud_oracle.rda`: Original unaltered dataset
- `fraud_fold.rda`: Folded dataset without upsampling
- `fraud_fold_upsample.rda`: Training dataset with v-cross folding, 5 folds, 3 repeats, upsampled to have a 3 to 1 ratio of not fraud to fraud.
- `fraud_fold_upsample_refined.rda`: Upsampled training resampled for model refinement



