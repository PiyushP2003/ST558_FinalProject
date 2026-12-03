#* @apiTitle NBA Player Points Prediction
#* @apiDescription Predicts NBA player points using a random forest model.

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
#* @param fg3a Three-point attempts
#* @param fta Free throw attempts
#* @param home Game location (Home or Away)
#* @param reb Total rebounds
#* @param ast Assists
#* @get /pred
function(res,
         minutes = default_minutes,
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
  
  # Check for invalid inputs
  if (nrow(new_data) != 1 ||
      anyNA(new_data) ||
      any(!is.finite(unlist(select(new_data, -home))))) {
    res$status <- 400
    return(list(error = "Invalid predictor values"))
  }
  
  if (any(select(new_data, -home) < 0)) {
    res$status <- 400
    return(list(error = "Numeric predictors must be nonnegative"))
  }
  
  if (new_data$fg3a > new_data$fga) {
    res$status <- 400
    return(list(error = "Three-point attempts cannot exceed field goal attempts"))
  }
  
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

# Example API calls

# Prediction using default values
# http://localhost:8000/pred

# Prediction using some of the predictors
# http://localhost:8000/pred?minutes=25&fga=12&home=Away

# Prediction using all seven predictors
# http://localhost:8000/pred?minutes=35&fga=20&fg3a=8&fta=5&home=Home&reb=6&ast=4