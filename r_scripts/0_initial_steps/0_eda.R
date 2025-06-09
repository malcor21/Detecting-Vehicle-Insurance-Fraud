# Missingness & factor EDA

# Load package(s)
library(tidyverse)
library(here)
library(naniar)

# load in data
fraud_oracle <- read_csv(here("data/fraud_oracle.csv")) |>
  janitor::clean_names() |>
  mutate(
    fraud_found_p = as.factor(fraud_found_p)
  )

# sandbox plots
gg_miss_var(fraud_oracle) +
  labs(
    title = "Missing Variables",
    subtitle = "There are no missing variables in this dataset"
  )

fraud_dist <- fraud_oracle |>
  ggplot(aes(x = fraud_found_p)) +
  geom_bar() +
  labs(
    x = "Fraud",
    y = "Count",
    title = "Was fraud found in this insurance claim?",
    subtitle = "0 = No, 1 = Yes"
  ) +
  scale_x_discrete(breaks = c(0,1)) +
  theme_minimal()

ggsave(fraud_dist, filename = here("figures/fraud_dist.jpg"))

# Revisited EDA - Refining ----

# loading data 
load(here("data/fraud_training.rda"))

# splitting part off
fraud_training |> 
  nrow()

fraud_eda <- fraud_training |> 
  slice_sample(n = 5500)

# Important vars from selection:
## age, rep_number, fault (policy and third party), week of month claimed,
## week of month, driver rating, base policy (liability, alll perils), policy type Sedan (liability),
## vehicle category (sport, sedan), number of suppliments (none), past # claims (none, 2-4), 
## address change claim (other, no), day of week , vehicle price (20k-29k), age of vehicle (7)

# skimr
fraud_eda |> 
  skimr::skim_without_charts()

 