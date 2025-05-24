# Data cleaning

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)

# handle common conflicts
tidymodels_prefer()

# load in dataset
load(here("data/fraud_training.rda"))