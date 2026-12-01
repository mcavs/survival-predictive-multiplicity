source("task.R")
source("data_split.R")
source("modeling.R")
source("batch_train_runner.R")

# Test 5 iterations of xgboost on FD001
grid <- get_grid("xgboost")[1:5, ]
raw_data <- read.csv("train_FD001.csv")
task <- make_task(raw_data)
split <- data_split(task)

for (i in 1:nrow(grid)) {
  m <- train_model(task, split, grid[i,,drop=FALSE], model_type="xgboost")
  pr <- m$predict(task, split$test)
  cat(sprintf("Config %d: cindex = %.4f\n", i, pr$score(msr("surv.cindex"))))
}
print("Test completed successfully!")
