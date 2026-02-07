# SBS Core Models: Logic Rules
# Version: 1.6 (Hardened + Integrated + Unit Aware)
# Role: The Nervous System - State Interpretation & Signal Processing

#' Smooth S before differentiating
#' This handles the 'could not find function' error in Test 03.
#' Uses a moving average to damp environmental jitter.
sbs_smooth_s <- function(S, k = 3) {
  if (length(S) < k) return(S)
  # Ensure stats package is available for the filter function
  S_s <- stats::filter(S, rep(1/k, k), sides = 2)
  # Fill edge NAs to ensure derivatives can be calculated at the boundaries
  S_s[is.na(S_s)] <- S[is.na(S_s)]
  return(as.numeric(S_s))
}

#' Calculate Systemic Derivatives
#' Extracts Velocity and Gamma (Acceleration/Snap).
sbs_calc_derivatives <- function(s_vector, dt = 6) {
  # First Derivative: Velocity
  velocity <- c(NA, diff(s_vector) / dt)
  
  # Second Derivative: Gamma (The Snap)
  # We pad with NAs to maintain vector alignment with the input
  gamma <- c(NA, NA, diff(velocity[!is.na(velocity)]) / dt)
  
  return(list(
    velocity = velocity,
    gamma = abs(gamma)
  ))
}

#' Calculate Dynamic Thresholds
#' Determines the "Maturity Floor" by analyzing baseline noise.
#' @param gamma The calculated Gamma vector from sbs_calc_derivatives
#' @param baseline_idx Indices representing the 'mature' or 'stagnant' period
#' @param sensitivity Scalar to adjust floors for different units (Default 1.0 for Pressure, 0.1 for Spatial)
#' @return A list containing the 'Plastic' and 'Snap' thresholds
calc_thresholds <- function(gamma, baseline_idx = 1:4, sensitivity = 1.0) {
  # Extract finite values from the baseline window to establish the noise floor
  base <- gamma[baseline_idx]
  base <- base[is.finite(base)]
  
  # Fail-safe: If baseline is too small or missing, provide standard defaults
  if (length(base) < 2) {
    return(list(
      plastic = 0.05 * sensitivity, 
      snap    = 0.10 * sensitivity
    ))
  }
  
  # The Statistical Audit:
  mu <- mean(base, na.rm = TRUE)
  sdv <- sd(base, na.rm = TRUE)
  
  # Hardening v1.6: Dynamic floors scaled by sensitivity to support 
  # both Pressure (mb) and Spatial (Lat/Lon) domains.
  floor_p <- 0.02 * sensitivity
  floor_s <- 0.05 * sensitivity
  
  return(list(
    plastic = max(mu + 2 * sdv, floor_p),
    snap    = max(mu + 4 * sdv, floor_s)
  ))
}

#' Classify Systemic State
#' Maps numerical derivatives to the SBS VSTE regime.
classify_state <- function(gamma, thr) {
  state <- rep("ELASTIC", length(gamma))
  
  # Threshold Logic
  state[gamma > thr$plastic] <- "PLASTIC"
  state[gamma > thr$snap]    <- "SNAP"
  
  # Handle the 'Calibrating' phase where derivatives haven't initialized
  state[is.na(gamma)] <- "CALIBRATING"
  
  return(state)
}

# --- LEGACY ALIASES (The Handshake) ---
# Ensuring compatibility with legacy scripts while maintaining sbs_ naming rigor.
smooth_S <- sbs_smooth_s
calc_derivatives <- sbs_calc_derivatives

# ---
# "Logic is the filter that distinguishes a signal's breathing from its breaking."