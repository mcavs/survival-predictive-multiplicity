suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(mlr3)
  library(mlr3proba)
  library(mlr3extralearners)
  library(mlr3pipelines)
  library(parallel)
})

# Source dependencies
source("task.R")
source("data_split.R")
source("modeling.R")

# Define full 22,500 grid generators
get_grid <- function(model_type) {
  if (model_type == "rfsrc") {
    grid <- expand.grid(
      ntree     = seq(100, 1900, length.out = 10),
      mtry      = seq(1, 9, length.out = 5),
      nodesize  = seq(5, 85, length.out = 5),
      nodedepth = seq(5, 85, length.out = 5),
      splitrule = c("logrank", "logrankscore", "bs.gradient"),
      nsplit    = seq(5, 15, length.out = 6)
    )
    colnames(grid) <- c("ntree", "mtry", "nodesize", "nodedepth", "splitrule", "nsplit")
  } else if (model_type == "xgboost") {
    grid <- expand.grid(
      nrounds          = seq(50, 500, length.out = 10),
      max_depth        = seq(2, 10, length.out = 5),
      learning_rate    = c(0.01, 0.05, 0.1, 0.2, 0.3),
      min_child_weight = c(1, 3, 5, 7, 9),
      subsample        = c(0.6, 0.8, 1.0),
      colsample_bytree = seq(0.5, 1.0, length.out = 6)
    )
    colnames(grid) <- c("nrounds", "max_depth", "learning_rate", "min_child_weight", "subsample", "colsample_bytree")
  } else if (model_type == "aorsf") {
    grid <- expand.grid(
      n_tree          = seq(100, 1900, length.out = 10),
      mtry            = seq(1, 9, length.out = 5),
      leaf_min_obs    = seq(5, 85, length.out = 5),
      n_split         = seq(1, 9, length.out = 5),
      control_type    = c("fast", "cph", "net"),
      sample_fraction = seq(0.5, 1.0, length.out = 6)
    )
    colnames(grid) <- c("n_tree", "mtry", "leaf_min_obs", "n_split", "control_type", "sample_fraction")
  } else if (model_type == "coxboost") {
    grid <- expand.grid(
      stepno          = seq(40, 600, length.out = 15),
      penalty         = seq(50, 2450, length.out = 25),
      stepsize.factor = c(0.1, 0.25, 0.5, 0.75, 1.0),
      criterion       = c("pscore", "score", "hscore"),
      sf.scheme       = c("sigmoid", "linear"),
      standardize     = c(TRUE, FALSE)
    )
    colnames(grid) <- c("stepno", "penalty", "stepsize.factor", "criterion", "sf.scheme", "standardize")
  } else {
    stop("Unknown model_type")
  }
  return(grid)
}

run_experiment <- function(dataset_name, model_type, batch_size = 500) {
  cat(sprintf("\n[%s] Starting 22,500 training for Dataset: %s | Model: %s\n", Sys.time(), dataset_name, model_type))
  
  # File paths
  perf_file <- paste0("perf_", dataset_name, "_", model_type, ".rds")
  crank_file <- paste0("crank_", dataset_name, "_", model_type, ".rds")
  resp_file <- paste0("resp_", dataset_name, "_", model_type, ".rds")
  chk_file  <- paste0("checkpoint_", dataset_name, "_", model_type, ".rds")
  
  # Check if final file already exists and is complete
  if (file.exists(perf_file)) {
    existing_perf <- readRDS(perf_file)
    if (nrow(existing_perf) == 22500) {
      cat(sprintf("[%s] Already completed 22,500 models for %s %s. Skipping.\n", Sys.time(), dataset_name, model_type))
      return(NULL)
    }
  }
  
  # Load data and prepare task
  csv_file <- paste0("train_", dataset_name, ".csv")
  if (!file.exists(csv_file)) {
    stop(sprintf("Data file %s not found!", csv_file))
  }
  raw_data <- read.csv(csv_file)
  task <- make_task(raw_data)
  split <- data_split(task)
  
  grid <- get_grid(model_type)
  n_total <- nrow(grid)
  cat(sprintf("[%s] Full grid size: %d\n", Sys.time(), n_total))
  
  # Resume from checkpoint if present
  start_idx <- 1
  cind <- numeric(n_total)
  dcal <- numeric(n_total)
  ibri <- numeric(n_total)
  resp <- vector("list", n_total)
  cran <- vector("list", n_total)
  
  if (file.exists(chk_file)) {
    chk <- readRDS(chk_file)
    start_idx <- chk$last_idx + 1
    cind <- chk$cind
    dcal <- chk$dcal
    ibri <- chk$ibri
    resp <- chk$resp
    cran <- chk$cran
    cat(sprintf("[%s] Resuming from checkpoint at index %d\n", Sys.time(), start_idx))
  }
  
  if (start_idx > n_total) {
    cat(sprintf("[%s] All models already evaluated in checkpoint. Finalizing files.\n", Sys.time()))
  } else {
    t_start <- Sys.time()
    for (i in start_idx:n_total) {
      hyp <- grid[i, , drop = FALSE]
      
      # Train with error handling
      mod <- tryCatch({
        train_model(task, split, hyp = hyp, model_type = model_type)
      }, error = function(e) {
        NULL
      })
      
      if (!is.null(mod)) {
        pr <- mod$predict(task, split$test)
        cind[i]   <- tryCatch(pr$score(msr("surv.cindex")), error = function(e) NA)
        dcal[i]   <- tryCatch(pr$score(msr("surv.dcalib")), error = function(e) NA)
        ibri[i]   <- tryCatch(pr$score(msr("surv.graf")),   error = function(e) NA)
        resp[[i]] <- pr$response
        cran[[i]] <- pr$crank
      } else {
        cind[i]   <- NA
        dcal[i]   <- NA
        ibri[i]   <- NA
        resp[[i]] <- NA
        cran[[i]] <- NA
      }
      
      # Logging and Checkpointing
      if (i %% 100 == 0 || i == n_total) {
        elapsed <- as.numeric(difftime(Sys.time(), t_start, units = "mins"))
        speed <- (i - start_idx + 1) / elapsed
        cat(sprintf("[%s] %s | %s -> %d / %d completed (%.1f%%) | Speed: %.1f models/min\n", 
                    format(Sys.time(), "%H:%M:%S"), dataset_name, model_type, i, n_total, 100 * i / n_total, speed))
      }
      
      if (i %% batch_size == 0 || i == n_total) {
        saveRDS(list(last_idx = i, cind = cind, dcal = dcal, ibri = ibri, resp = resp, cran = cran), chk_file)
      }
    }
  }
  
  # Final save
  perf <- data.frame(cindex = cind, dcalibration = dcal, brier = ibri)
  saveRDS(perf, perf_file)
  saveRDS(cran, crank_file)
  saveRDS(resp, resp_file)
  
  if (file.exists(chk_file)) {
    unlink(chk_file)
  }
  cat(sprintf("[%s] Completed & saved: %s | %s\n", Sys.time(), dataset_name, model_type))
}

# Runner functions defined. Execute via orchestrator or CLI arguments.
