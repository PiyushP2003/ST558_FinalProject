library(plumber)
library(tidyverse)
library(tidymodels)
library(ranger)
library(arrow)

final_model <- readRDS("final_model.rds")

nba <- read_parquet("data/nba_2025_26.parquet")

# Default values for the predictors
default_minutes <- mean(nba$minutes)
default_fga <- mean(nba$fga)
default_fg3a <- mean(nba$fg3a)
default_fta <- mean(nba$fta)
default_reb <- mean(nba$reb)
default_ast <- mean(nba$ast)

default_home <- ifelse(
  sum(nba$home) >= sum(!nba$home),
  "Home",
  "Away"
)

#* Predict points scored by an NBA player
#* @param minutes Minutes played
#* @param fga Field goal attempts
#* @param fg3a Three-point field goal attempts
#* @param fta Free throw attempts
#* @param home Home or Away
#* @param reb Total rebounds
#* @param ast Total assists
#* @get /pred
function(minutes = default_minutes,
         fga = default_fga,
         fg3a = default_fg3a,
         fta = default_fta,
         home = default_home,
         reb = default_reb,
         ast = default_ast) {
  
  new_data <- tibble(
    minutes = as.numeric(minutes),
    fga = as.numeric(fga),
    fg3a = as.numeric(fg3a),
    fta = as.numeric(fta),
    home = factor(home, levels = c("Away", "Home")),
    reb = as.numeric(reb),
    ast = as.numeric(ast)
  )
  
  prediction <- predict(
    extract_fit_parsnip(final_model),
    new_data = new_data
  )
  
  list(predicted_points = prediction$.pred)
}

#* Information about the project
#* @get /info
function() {
  list(
    name = "Piyush Patil",
    website = "https://piyushp2003.github.io/ST558_FinalProject/"
  )
}