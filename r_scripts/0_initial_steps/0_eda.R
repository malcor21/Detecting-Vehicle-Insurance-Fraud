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
load(here("data/fraud_upsample.rda"))

# splitting part off
fraud_training |> 
  nrow()

fraud_eda <- fraud_training |> 
  slice_sample(n = 5500)

# Important vars from selection:
## age, rep_number, fault (policy and third party), week of month claimed,
## week of month, driver rating, base policy (liability, alll perils), policy type (liability),
## vehicle category (sport, sedan), number of suppliments (none), past # claims (none, 2-4), 
## address change claim (other, no), day of week , vehicle price (20k-29k), age of vehicle (7)

# skimr
fraud_eda |> 
  skimr::skim_without_charts()

## examining month ----
table(fraud_upsample$month, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
    names_from = Var2, 
    values_from = Freq,
    names_prefix = "fraud_"
  ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )

## examining make ----
table(fraud_upsample$make, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
    names_from = Var2, 
    values_from = Freq,
    names_prefix = "fraud_"
  ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )

fraud_make_eda <- fraud_upsample |> 
  ggplot(aes(y = make, fill = fraud_found_p)) +
  geom_bar() +
  labs(
    y = "Make of vehicle",
    x = NULL,
    title = "Fraud incidence by vehicle make",
    fill = "Fraud"
  )

ggsave(fraud_make_eda, filename = here("figures/fraud_make_eda.jpg"))

## examining age_of_vehicle ----
table(fraud_upsample$age_of_vehicle, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
    names_from = Var2, 
    values_from = Freq,
    names_prefix = "fraud_"
  ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )
# young is way different - maybe don't otherize

## examining numbmer_of_cars ----
table(fraud_upsample$number_of_cars, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
    names_from = Var2, 
    values_from = Freq,
    names_prefix = "fraud_"
  ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )
# combine 3/4 and 5/8 and more than 8

num_cars_viz <- fraud_eda |> 
  ggplot(aes(x = number_of_cars, fill = fraud_found_p)) +
  geom_bar() + 
  labs(
    y = "Policy type",
    title = "Fraud by policy type", 
    x = NULL,
    color = "Fraud"
  )

ggsave(policy_type_viz, filename = here("figures/policy_type_viz.jpg"))

## examining age ----
fraud_eda |> 
  ggplot(aes(fraud_found_p, age)) +
  geom_boxplot()

fraud_eda |> 
  ggplot(aes(x = age, color = fraud_found_p)) +
  geom_density()
 # doesn't really seem that different, not sure what would be useful here

## driver_rating ----
table(fraud_upsample$driver_rating, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
    names_from = Var2, 
    values_from = Freq,
    names_prefix = "fraud_"
  ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )

## rep_number ----
unique(fraud_eda$rep_number)

fraud_eda |> 
  ggplot(aes(x = rep_number, color = fraud_found_p)) +
  geom_density()
# fraud has different rep numbers: more mid numbers, far fewer low numbers; while non-fraud is more or less constant
# can't really explain this intuitively - why would the rep matter?

table(fraud_eda$rep_number, fraud_eda$fraud_found_p)
306/25
281/39

## fault ----
table(fraud_eda$fault, fraud_eda$fraud_found_p)

3589/453
1443/26
# third party way less likely. But can't do anything here in terms of preproc

## week of month claimed ----
week_of_month_viz <- fraud_eda |> 
  ggplot(aes(x = week_of_month_claimed, fill = fraud_found_p)) +
  geom_bar() + 
  labs(
    x = "Week of month that claim was filed",
    title = "Fraud by week of claim filing", 
    y = NULL,
    color = "Fraud"
  )

ggsave(week_of_month_viz, filename = here("figures/week_of_month_viz.jpg"))

table(fraud_eda$week_of_month_claimed, fraud_eda$fraud_found_p)
1147/119
1180/107
1139/114
1132/107
423/34
# maybe we could do a separate dummy for 5th week, but small sample size anyway

## week of month ----
table(fraud_eda$week_of_month, fraud_eda$fraud_found_p)
994/101
1143/115
1196/122
1134/92
554/49
# same here but for 4th/5th

## driver rating ----
fraud_eda |> 
  ggplot(aes(x = driver_rating, color = fraud_found_p)) +
  geom_density()

table(fraud_eda$driver_rating, fraud_eda$fraud_found_p)
1135/119
1196/115
1246/127
1244/118
# seems to track almost exactly. Not sure how this is useful

## base policy ----
table(fraud_eda$base_policy, fraud_eda$fraud_found_p)
# ALL LOOK USEFUL. Nothing to do here

## policy type ----
table(fraud_eda$policy_type, fraud_eda$fraud_found_p)

1289/196
1820/209
1688/24
91/26
113/22

(91+26)/5500
# reconsider otherization. see doc

## vehicle category ----
table(fraud_eda$vehicle_category, fraud_eda$fraud_found_p)
# already captured fine

## number of suppliments ----
table(fraud_eda$number_of_suppliments, fraud_eda$fraud_found_p)
830/78
683/56
1318/102
2190/243
# could refactor but prob not necessary

## past # claims ----
table(fraud_eda$past_number_of_claims, fraud_eda$fraud_found_p)
1150/111
1795/153
690/37
1380/178
# could combine 1 and 2-4, but also not necessary

## address claims change ----
table(fraud_eda$address_change_claim, fraud_eda$fraud_found_p)
52/3
81/34
200/17
3688/423
# interesting - maybe 2-3 years can be its own category (rather than being otherized)

## day of week ----
table(fraud_eda$day_of_week, fraud_eda$fraud_found_p)
765/89
845/84
643/65
582/64
735/72
746/53
706/52
# maybe a tuesday/wednesday vs everything else, but probably not necessary (just loses info)

## vehicle price ----
fraud_eda |> 
  ggplot(aes(x = vehicle_price, fill = fraud_found_p)) +
  geom_bar()

table(fraud_eda$vehicle_price, fraud_eda$fraud_found_p)
155/16
28/3
# no need to change otherization

## age of vehicle ----
vehicle_age_eda <- fraud_eda |> 
  mutate(
    Fraud = fraud_found_p,
    age_of_vehicle = factor(age_of_vehicle, levels = c("new", "2 years", "3 years", "4 years", "5 years", "6 years", "7 years", "more than 7"))
  ) |> 
  ggplot(aes(x = age_of_vehicle, fill = fraud_found_p)) +
  geom_bar() +
  labs(
    x = "Age of vehicle",
    y = NULL,
    title = "Fraud incidence by vehicle age",
    fill = "Fraud"
  )

ggsave(vehicle_age_eda, filename = here("figures/vehicle_age_eda.jpg"))

table(fraud_eda$age_of_vehicle, fraud_eda$fraud_found_p)
48/6
80/11
# Prob no need to re-otherize

## Thinking about steps ----
load(here("data/fraud_upsample.rda"))

fraud_upsample |> 
  nrow()/5

# policy type
table(fraud_upsample$policy_type, fraud_upsample$fraud_found_p)
(129+135)/1895.4  

policy_type_viz <- fraud_eda |> 
  ggplot(aes(y = policy_type, fill = fraud_found_p)) +
  geom_bar() + 
  labs(
    y = "Policy type",
    title = "Fraud by policy type", 
    x = NULL,
    color = "Fraud"
  )

ggsave(policy_type_viz, filename = here("figures/policy_type_viz.jpg"))

# sport collision is already its own column i guess

# fraud upsample
table(fraud_upsample$number_of_suppliments, fraud_upsample$fraud_found_p)
1207/422
975/233
1760/513
3184/1183
# let's combine non and 1 to 2

# past # claims
table(fraud_upsample$past_number_of_claims, fraud_upsample$fraud_found_p)
1645/591
2504/688
963/196
2014/876
# no reason to combine

# address change
table(fraud_upsample$address_change_claim, fraud_upsample$fraud_found_p)
(88+22)/1895.4 # not otherized, but close. Maybe set lower threshold here?
(95+157)/1895.4

# day of week
table(fraud_upsample$day_of_week, fraud_upsample$fraud_found_p)
1119/419
1162/441
923/332
799/289
1026/323
1084/282
1013/265
# tues and wed are nearly the same, so combine
# fri and mon are nearly the same, so combine
# sun and thurs are nearly the same, so combine

# rep
table(fraud_upsample$rep_number, fraud_upsample$fraud_found_p) |> 
  as.data.frame() |>
  pivot_wider(
   names_from = Var2, 
   values_from = Freq,
   names_prefix = "fraud_"
   ) |> 
  mutate(
    ratio = fraud_0 / fraud_1
  )
