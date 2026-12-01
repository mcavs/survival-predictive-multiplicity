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

# SCANIA Models to train: xgboost, rfsrc, coxboost, aorsf
models <- c("xgboost", "rfsrc", "coxboost", "aorsf")

cat(sprintf("[%s] Local SCANIA Orchestrator initialized. Models to run: %s\n", Sys.time(), paste(models, collapse = ", ")))

for (m in models) {
  cat(sprintf("\n======================================================\n"))
  cat(sprintf("[%s] Launching -> Dataset: scania | Model: %s\n", Sys.time(), m))
  cat(sprintf("======================================================\n"))
  tryCatch({
    run_experiment("scania", m, batch_size = 500)
  }, error = function(e) {
    cat(sprintf("[ERROR] Failed on scania %s: %s\n", m, e$message))
  })
}

cat(sprintf("\n[%s] ALL SCANIA 22,500 MODEL RUNS COMPLETED ON LOCAL MACBOOK!\n", Sys.time()))
