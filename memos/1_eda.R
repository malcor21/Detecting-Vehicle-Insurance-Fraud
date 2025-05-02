# Missingness & factor EDA

# Load package(s)
library(tidymodels)
library(tidyverse)
library(here)
library(naniar)

# handle common conflicts
tidymodels_prefer()

fraud_oracle <- read_csv(here("data/fraud_oracle.csv")) |>
  janitor::clean_names() |>
  mutate(
    fraud_found_p = as.factor(fraud_found_p)
  )


gg_miss_var(fraud_oracle) +
  labs(
    title = "Missing Variables",
    subtitle = "There are no missing variables in this dataset"
  )

fraud_oracle |>
  ggplot(aes(x = fraud_found_p)) +
  geom_bar() +
  labs(
    x = "Fraud",
    y = "Count",
    title = "Was fraud found in this insurance claim?",
    subtitle = "0 = No, 1 = Yes"
  ) +
  scale_x_continuous(breaks = c(0,1)) +
  theme_minimal()

