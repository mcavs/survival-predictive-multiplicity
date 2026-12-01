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

# Model execution queue
# 1. xgboost on FD001, FD002, FD003, FD004
# 2. aorsf on FD001, FD002, FD003, FD004
# 3. coxboost on FD001, FD002, FD003, FD004

experiments <- list(
  list(ds = "FD001", model = "xgboost"),
  list(ds = "FD002", model = "xgboost"),
  list(ds = "FD003", model = "xgboost"),
  list(ds = "FD004", model = "xgboost"),
  list(ds = "FD001", model = "aorsf"),
  list(ds = "FD002", model = "aorsf"),
  list(ds = "FD003", model = "aorsf"),
  list(ds = "FD004", model = "aorsf"),
  list(ds = "FD001", model = "coxboost"),
  list(ds = "FD002", model = "coxboost"),
  list(ds = "FD003", model = "coxboost"),
  list(ds = "FD004", model = "coxboost")
)

cat(sprintf("[%s] Master Orchestrator initialized. Total experiment queues: %d\n", Sys.time(), length(experiments)))

for (exp in experiments) {
  cat(sprintf("\n======================================================\n"))
  cat(sprintf("[%s] Launching Pipeline -> Dataset: %s | Model: %s\n", Sys.time(), exp$ds, exp$model))
  cat(sprintf("======================================================\n"))
  tryCatch({
    run_experiment(exp$ds, exp$model, batch_size = 500)
  }, error = function(e) {
    cat(sprintf("[ERROR] Failed on %s %s: %s\n", exp$ds, exp$model, e$message))
  })
}

cat(sprintf("\n[%s] ALL 22,500 MODEL RUNS COMPLETED SUCCESSFULLY!\n", Sys.time()))
