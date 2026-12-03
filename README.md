# ST 558 Final Project

## Project Overview

This project uses player-level game statistics from the 2025-26 NBA season to predict the number of points scored by a player. The data comes from my second ST 558 project and contains 26,648 observations.

## Modeling

I compared a regression tree and a random forest using a 70/30 training and testing split. Both models were tuned using five-fold cross-validation with RMSE as the evaluation metric.

The regression tree had a test RMSE of 3.52, while the random forest had a test RMSE of 3.45. I selected the random forest and fitted it to the entire dataset.

## Project Website

The full modeling process and results can be found here:

https://piyushp2003.github.io/ST558_FinalProject/

## Project Files

- `index.qmd`: Data preparation, model fitting, tuning, and comparison.
- `data/`: NBA dataset used for the project.
- `final_model.rds`: Saved random forest model.
- `plumber.R`: API for obtaining predictions and project information.
- `Dockerfile`: Instructions for building the Docker image.
- `docs/`: Rendered Quarto website.

## Running the Docker Container

Build the Docker image:

```bash
docker build --platform linux/amd64 -t st558-finalproject .
```

Run the container:

```bash
docker run --platform linux/amd64 --rm -p 8000:8000 st558-finalproject
```

## API

The API contains two endpoints:

- `/pred`: Returns a predicted number of points based on the input variables. Default values are used for any predictors that are not provided.
- `/info`: Returns my name and the link to the project website.

Example API requests:

```text
http://localhost:8000/pred

http://localhost:8000/pred?minutes=25&fga=12&home=Away

http://localhost:8000/pred?minutes=35&fga=20&fg3a=8&fta=5&home=Home&reb=6&ast=5

http://localhost:8000/info
```

## Author

Piyush Patil

ST 558 - Fall 2026

North Carolina State University