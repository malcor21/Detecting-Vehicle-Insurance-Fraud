## Final Project Repo Setup

## Overview

This is the GitHub repository for Group 20nty6ix's Stat 301-3 Final Project. This project
seeks to employ machine learning workflows to for vehicle insurance claim fraud prediction. 

### Data Source

Our final project will utilize the “Vehicle Insurance Claim Fraud Detection” dataset on Kaggle, which was uploaded in 2022 by user Shivam Bansal.[^1] According to the attached discussion page, the dataset was taken from a 2020 Oracle case study. The ultimate source of the dataset is not quite clear from Oracle’s blog[^2] or demo GitHub repository,[^3] but we elect to use it on account of its reputable source and the lack of “red flags” indicating synthetic data.

[^1]: Shivam Bansal (2022), [Vehicle Insurance Claim Fraud Detection](https://www.kaggle.com/datasets/shivamb/vehicle-claim-fraud-detection)

[^2]: Charlie Berger (2020), [A Two-Step Process for Detecting Fraud using Oracle Machine Learning](https://blogs.oracle.com/machinelearning/post/a-two-step-process-for-detecting-fraud-using-oracle-machine-learning)

[^3]: AnalyticsandDataOracleUserCommunity (2021), [Machine Learning/claims](https://github.com/AnalyticsandDataOracleUserCommunity/MachineLearning.git)

## Table of Contents

### Sub-directories

- [`data`](data): contains original insurance claim and splitting objects
- [`figures`](figures): contains plots displayed in the memos and final report
- [`memos`](memos): contains the project memos detailing earlier parts of the project
- [`r_scripts`](r_scripts): R scripts working through the initial steps, model building and revisions
- [`recipes`](recipes): contains recipes used for variable selection and building models
- [`results`](results): results of the model tuning 

### Scripts

- 20nty6ix_executive_summary.qmd': file for creating the executive report
- 20nty6ix_executive_summary.html': html file for the executive report
- '20nty6ix_final_report.qmd': file for creating the final report
- '20nty6ix_final_report.html': html file for the final report

#### Note on Oversized Files and the Final Report

The Final Report `.qmd` file cannot be reproduced directly from this GitHub repository
due to the size of the loaded `stack_blend.rda` object. You can reproduce the Final Report
by generating or downloading `stack_blend.rda ` manually. You can download `stack_blend.rda`,
as well as other the large tuning objects generated during this project, at this
[Google Drive](https://drive.google.com/drive/folders/10crvnBa1vpW2-wI_DyfisBg091pZZnmP?usp=drive_link).

## Contact Information

This project was completed for a Northwestern University course on the Data
Science Minor track of the Program in Statistics. The creators of this project
can be contacted at:

- Andrew Ladhani, andrewladhani2027@u.northwestern.edu
- Reed Malcolm, reedmalcolm2025@u.northwestern.edu
- William Xie, williamxie2025@u.northwestern.edu