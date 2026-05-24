# Structural Change and Intertemporal Choice — Computational Macroeconomics

> Master's degree project — *N.F.*
> All rights reserved. See `LICENSE` for details.

---

## Overview

This project explores two foundational themes in macroeconomics through numerical simulation in MATLAB:

1. **Intertemporal consumption choice** under imperfect credit markets
2. **Structural change** — how the sectoral composition of an economy (Agriculture, Manufacturing, Services) evolves as income grows and prices shift

All models are solved numerically using MATLAB's `fsolve` to find the optimal consumption bundle from the first-order conditions of the consumer's problem.

---

## Project Structure

```
.
├── doc_codes1/
│   └── ps1_ex1.m              # Exercise 1 – Intertemporal choice
├── doc_codes2/
│   ├── ps1_ex2a.m             # Exercise 2a – Baseline economy (50/50 split)
│   ├── ps1_ex2b.m             # Exercise 2b – The role of inequality (20/80 split)
│   ├── ps1_ex2c.m             # Exercise 2c – The role of heterogeneous preferences
│   ├── ps1_ex2d.m             # Exercise 2d – Risk aversion (certainty vs lottery)
│   ├── ps1_ex2d_final.m       # Exercise 2d – Final version with local functions
│   └── solve_consumption_foc.p  # Compiled helper: FOC system solver
└── doc_codes3/
    ├── ps1_ex3a.m             # Exercise 3a – Multi-period model, four growth paths
    ├── ps1_ex3b.m             # Exercise 3b – Adding supply-side price dynamics
    └── solve_consumption_foc.p  # Compiled helper: FOC system solver
```

---

## Models and Methodology

### Exercise 1 — Intertemporal Choice with Imperfect Credit Markets

A consumer with Cobb-Douglas utility maximises consumption over two periods under a **kinked budget constraint**: the borrowing rate (`rB = 15%`) exceeds the saving rate (`rL = 7%`), creating three possible regimes.

The script automatically determines which regime the consumer falls into:

| Regime | Condition | Interest rate used |
|--------|-----------|--------------------|
| Saver | Optimal `c1` at `rL` ≤ endowment | `rL` |
| Borrower | Optimal `c1` at `rB` ≥ endowment | `rB` |
| Autarky | Neither extreme is optimal | `c1 = w1`, `c2 = w2` |

**Output:** budget constraint plot with kink point, optimal bundle `(c1*, c2*)`, and tangent indifference curve.

---

### Exercise 2 — Structural Composition: Demand-Side Analysis

A **Stone-Geary CES utility function** is used across three sectors:

$$U = \left[ \sum_{i} \omega_i (c_i + \bar{c}_i)^{\rho} \right]^{1/\rho}, \quad \rho = \frac{\varepsilon - 1}{\varepsilon}$$

where `c̄_i` are subsistence parameters: negative for necessities (Agriculture), zero for neutral goods (Manufacturing), positive for luxuries (Services). This generates **non-linear Engel curves** — the key demand-side mechanism behind structural change.

The consumer's optimum is found by solving the FOC system numerically via `fsolve`.

**Scenarios:**

**2a — Baseline Economy (50/50 income split, identical preferences)**
Solves for a representative consumer and aggregates. Serves as the reference case.

**2b — The Role of Income Inequality (20/80 income split)**
Poor and rich consumers are solved separately, then aggregated. Shows how redistribution shifts sectoral expenditure shares even with identical preferences — because Stone-Geary preferences are non-homothetic.

**2c — The Role of Heterogeneous Preferences (50/50, different preferences)**
Same income split as 2a, but consumers have different `ω` and `c̄` parameters. Isolates the effect of preference heterogeneity on aggregate sectoral composition.

**2d — Risk Aversion**
Compares two economies:
- **Economy A:** certain income `= E[Y]`
- **Economy B:** lottery (35% or 65% of aggregate income with equal probability)

The consumer is risk averse if `U(E[Y]) > E[U(Y)]`, which holds when `ε < 1` (concave CES). The script computes both utility levels and determines the rational choice.

**Output for all scenarios:** three-panel pie charts (Consumer 1 / Consumer 2 / Aggregate expenditure shares).

---

### Exercise 3 — Structural Change: Multi-Period Dynamic Model

#### 3a — Demand-Side Dynamics (Four Income Growth Paths)

Simulates 100 periods with two consumers (50/50 split) and **four income growth regimes**:

| Economy | Law of motion | Key feature |
|---------|---------------|-------------|
| Constant | `W_t = W_{t-1} × (1 + α)` | Stable percentage growth |
| Exponential | `W_t = W_{t-1}^{1+β}` | Accelerating growth |
| Logarithmic | `W_t = W_{t-1} + γ ln(W_{t-1})` | Decelerating growth |
| Additive | `W_t = W_{t-1} + δ W_{t-1}²` | Growth proportional to level squared |

At each period, the FOC system is solved for both consumers, and aggregate nominal expenditure shares are tracked over time. This isolates the **demand-side** driver of structural change: rising income shifts spending from necessities toward luxuries via Engel curve effects.

#### 3b — Supply-Side Dynamics (Baumol Effect)

Extends 3a by introducing **sector-specific productivity growth**, which drives endogenous price changes:

$$P_{i,t} = \frac{P_{i,t-1}}{1 + g_i}$$

Productivity grows fastest in Manufacturing, then Agriculture, and slowest in Services. As a result, relative prices shift over time — Services become progressively more expensive — replicating the **Baumol cost disease** mechanism.

All four income paths from 3a are simulated with dynamic prices. The script computes and plots both:
- **Nominal expenditure shares** `(P_t · c) / W_t` — what households actually spend
- **Real expenditure shares** `(P_0 · c) / Σ(P_0 · c)` — quantities valued at base-period prices

Comparing the two reveals how much of the observed shift toward Services in nominal terms reflects genuine preference for more services, versus simply higher prices.

---

## Requirements

- MATLAB R2020a or later
- The `.p` file (`solve_consumption_foc.p`) must be in the same folder as the scripts that use it — it is a pre-compiled helper function and cannot be inspected directly

No additional toolboxes are required beyond MATLAB's standard Optimization Toolbox (for `fsolve`).

---

## Usage

Each script is self-contained. Run any `.m` file directly in MATLAB — all parameters are defined at the top of each script and can be adjusted for sensitivity analysis.

---

## License

This project is protected by copyright. See the [`LICENSE`](LICENSE) file for full terms.
**Reusing, copying, modifying, or redistributing** the code without explicit written permission from the author is not permitted.
