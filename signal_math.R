# SBS Core Models: Signal Math
# Version: 1.2 (Hardened)
# Role: The Brain - Universal Derivative Engine

#' Robust scaling helper (Z-Score)
sbs_robust_z <- function(x) {
  med <- median(x, na.rm = TRUE)
  madv <- mad(x, constant = 1, na.rm = TRUE)
  if (is.na(madv) || madv == 0) return(rep(0, length(x)))
  (x - med) / madv
}

#' Smooth S before differentiating
#' This handles the 'could not find function' error in Test 03
sbs_smooth_s <- function(S, k = 3) {
  if (length(S) < k) return(S)
  S_s <- stats::filter(S, rep(1/k, k), sides = 2)
  # Fill edge NAs so derivatives work
  S_s[is.na(S_s)] <- S[is.na(S_s)]
  return(as.numeric(S_s))
}

#' Calculate Signal Consistency (S)
sbs_calc_s <- function(features) {
  F_mat <- as.matrix(features)
  n <- nrow(F_mat)
  dist_vec <- rep(0, n)
  if (n < 2) return(dist_vec)
  
  for(i in 2:n) {
    # Calculate Euclidean distance between consecutive points
    dist_vec[i] <- sqrt(sum((F_mat[i,] - F_mat[i-1,])^2, na.rm = TRUE))
  }
  return(dist_vec)
}

#' Calculate Systemic Derivatives
sbs_calc_derivatives <- function(s_vector, dt = 6) {
  # First Derivative: Velocity
  velocity <- c(NA, diff(s_vector) / dt)
  
  # Second Derivative: Gamma (The Snap)
  gamma <- c(NA, NA, diff(velocity[!is.na(velocity)]) / dt)
  
  return(list(
    velocity = velocity,
    gamma = abs(gamma)
  ))
}