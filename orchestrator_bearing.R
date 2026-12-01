suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(mlr3)
  library(mlr3proba)
  library(mlr3extralearners)
  library(mlr3pipelines)
})

source("task.R")
source("data_split.R")
source("modeling.R")
source("batch_train_runner.R")

# Mac mini Bearing Experiments: all 4 models (22,500 grid each)
models <- c("xgboost", "coxboost", "rfsrc", "aorsf")

cat(sprintf("[%s] Mac mini Bearing Orchestrator initialized. Models to run: %s\n", Sys.time(), paste(models, collapse = ", ")))

for (m in models) {
  cat(sprintf("\n======================================================\n"))
  cat(sprintf("[%s] Launching -> Dataset: bearing | Model: %s\n", Sys.time(), m))
  cat(sprintf("======================================================\n"))
  tryCatch({
    run_experiment("bearing", m, batch_size = 500)
  }, error = function(e) {
    cat(sprintf("[ERROR] Failed on bearing %s: %s\n", m, e$message))
  })
}

cat(sprintf("\n[%s] ALL BEARING 22,500 MODEL RUNS COMPLETED ON MAC MINI!\n", Sys.time()))
