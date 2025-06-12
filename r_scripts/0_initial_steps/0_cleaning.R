# Data cleaning

# Load package(s)
library(tidyverse)
library(here)
library(naniar)

# load in data ----
fraud_oracle <- read_csv(here("data/fraud_oracle.csv")) |>
  janitor::clean_names() |>
  mutate(
    across(.cols = -c(age, policy_number, week_of_month, week_of_month_claimed, rep_number, deductible, driver_rating, year), .fns = as.factor)
  )

# viewing data ----
fraud_oracle %>% 
  skimr::skim_without_charts()

fraud_oracle %>% 
  select(age, age_of_policy_holder) |> 
  view()


fraud_oracle <- fraud_oracle %>% 
  filter(age != 0)

# light eda ----
fraud_oracle %>% 
  ggplot(aes(x = make)) +
  geom_bar()


fraud_oracle %>% 
  ggplot(aes(x = rep_number)) +
  geom_histogram()

fraud_oracle %>% 
  ggplot(aes(x = deductible)) +
  geom_histogram()

fraud_oracle %>% 
  ggplot(aes(x = year)) +
  geom_histogram()

fraud_oracle %>% 
  ggplot(aes(x = age_of_vehicle)) +
  geom_bar()

fraud_oracle %>% 
  ggplot(aes(x = age_of_policy_holder)) +
  geom_bar()

fraud_oracle %>% 
  ggplot(aes(x = agent_type)) +
  geom_bar()

fraud_oracle %>% 
  ggplot(aes(x = address_change_claim)) +
  geom_bar()

fraud_oracle %>% 
  ggplot(aes(x = number_of_cars)) +
  geom_bar()

fraud_oracle %>% 
  ggplot(aes(x = base_policy)) +
  geom_bar()

# saving out data
save(fraud_oracle, file = here("data/fraud_oracle.rda"))
