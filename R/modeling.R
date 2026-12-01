train_model <- function(task, split, hyp = NULL, model_type = "rfsrc") {
  
  if (model_type == "rfsrc") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.rfsrc"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.rfsrc",
                      ntree          = hyp$ntree,                   
                      mtry           = hyp$mtry,                    
                      nodesize       = hyp$nodesize,                
                      nodedepth      = hyp$nodedepth,                 
                      splitrule      = as.character(hyp$splitrule),   
                      nsplit         = hyp$nsplit),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "ranger") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.ranger"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.ranger",
                      num.trees          = hyp$num.trees,                   
                      mtry               = hyp$mtry,                    
                      min.node.size      = hyp$min.node.size,                
                      max.depth          = hyp$max.depth,                 
                      splitrule          = as.character(hyp$splitrule),   
                      num.random.splits  = hyp$num.random.splits),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "xgboost") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.xgboost.cox"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.xgboost.cox",
                      booster           = "gbtree",
                      nrounds           = hyp$nrounds,                   
                      max_depth         = hyp$max_depth,                    
                      learning_rate     = hyp$learning_rate,                
                      min_child_weight  = hyp$min_child_weight,                 
                      subsample         = hyp$subsample,   
                      colsample_bytree  = hyp$colsample_bytree),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "aorsf") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.aorsf"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.aorsf",
                      n_tree          = hyp$n_tree,                   
                      mtry            = hyp$mtry,                    
                      leaf_min_obs    = hyp$leaf_min_obs,                
                      n_split         = hyp$n_split,                 
                      control_type    = as.character(hyp$control_type),   
                      sample_fraction = hyp$sample_fraction),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "coxboost") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.coxboost"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.coxboost",
                      stepno          = hyp$stepno,                   
                      penalty         = hyp$penalty,                    
                      stepsize.factor = hyp$stepsize.factor,                
                      criterion       = as.character(hyp$criterion),                 
                      sf.scheme       = as.character(hyp$sf.scheme),   
                      standardize     = hyp$standardize),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "cforest") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.cforest"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.cforest",
                      ntree        = hyp$ntree,                   
                      mtry         = hyp$mtry,                    
                      minsplit     = hyp$minsplit,                
                      minbucket    = hyp$minbucket,                 
                      testtype     = as.character(hyp$testtype),   
                      maxdepth     = hyp$maxdepth),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else if (model_type == "glmnet") {
    if(is.null(hyp)){
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.glmnet"),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    } else{
      model = ppl(
        "responsecompositor",
        learner = lrn("surv.glmnet",
                      alpha            = hyp$alpha,                   
                      nlambda          = hyp$nlambda,                    
                      lambda.min.ratio = hyp$lambda.min.ratio,                
                      standardize      = hyp$standardize,                 
                      stype            = hyp$stype,   
                      thresh           = hyp$thresh),
        method = "rmst",
        overwrite = TRUE,
        graph_learner = TRUE
      )
    }
  } else {
    stop("Unknown model_type")
  }
  
  model$train(task, row_ids = split$train)
  return(model)
}

