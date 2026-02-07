sbs-core-models

The Brain: Universal Signal Math & Logic Rules

This repository contains the domain-agnostic mathematical core of the Signal-Based Systems (SBS) framework. It serves as the primary engine for calculating systemic derivatives and identifying Curvature Snaps across all monitored regimes—physical, behavioral, and institutional.

1. Core Logic: The $d^2S/dt^2$ Signature

The engine identifies failure not as an event, but as the acceleration of uncertainty.

signal_math.R: The universal derivative engine. It calculates Signal Consistency ($S$), Velocity ($dS/dt$), and Gamma ($\Gamma$: $d^2S/dt^2$).

logic_rules.R: The systemic nervous system. It maps numerical derivatives to the VSTE state machine (Elastic, Plastic, Snap) and manages dynamic sensitivity thresholds based on baseline noise.

2. The SBS Variable Canon

All systems monitored by this engine are mapped to four core variables:

V (Capacity): The tangible output or "Mask" of the system (e.g., GDP, Benchmarks, Snowfall).

S (Signal Integrity): The underlying truth, "Luster," or "Quiet" of the system.

T (Strain): The internal load, entropy, or "Cost of Carry."

E (Restoration): The velocity of repair and accountability.

3. Usage

These scripts are designed to be sourced by domain-specific repositories (e.g., sbs-weather-signals, sbs-financial-signals) to ensure 1.0 Fidelity in diagnostic reporting.

# Example Implementation
source("sbs-core-models/signal_math.R")
source("sbs-core-models/logic_rules.R")

# Ingest and Process
S_vector <- sbs_calc_s(raw_features)
derivs   <- sbs_calc_derivatives(S_vector, dt = 6)
state    <- classify_state(derivs$gamma, thresholds)


4. License

This project is licensed under the GNU General Public License v3.0. See the LICENSE file for full terms.

“Logic is the filter that distinguishes a signal's breathing from its breaking.”