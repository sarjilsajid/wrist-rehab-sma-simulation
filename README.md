# Soft Continuum Robotic Wrist Rehabilitation – SMA Actuation with Assist-As-Needed Control

MATLAB/Simulink simulation from my MSc dissertation (Mechatronics and Robotics Engineering, University of Leeds, 2026), supervised by Prof. Shane Xie.

The project models a **soft continuum wrist sleeve** driven by **Nitinol shape-memory-alloy (SMA) springs** and controlled by an **Assist-As-Needed (AAN)** law: the device helps more when the patient struggles and backs off when they can move on their own. This is a design and simulation study; no physical prototype was built.

![Tracking error across patient conditions](results/figures/summary_rmse_comparison.png)

## What the simulation does

It runs **16 closed-loop cases**: 4 wrist movements × 4 patient conditions.

- **Movements:** flexion (+25°), extension (−25°), radial deviation (+18°), ulnar deviation (−18°), following smooth sinusoidal rehabilitation trajectories
- **Patient conditions:** healthy, mild, moderate and severe impairment, modelled as decreasing voluntary muscle contribution (95% → 20%) with increasing delay and disturbance

Each 10-second case runs at a 1 kHz time step and records joint angle, tracking error, assist torque, patient torque, and SMA temperature, displacement and force.

## How it works

```
desired trajectory ──► AAN controller ──► SMA actuator model ──► wrist dynamics ──► actual angle
                            ▲                                          ▲                │
                            │                patient torque ───────────┘                │
                            └────────────────────── feedback ───────────────────────────┘
```

| Module | File | What it models |
|---|---|---|
| Parameters | `src/project_parameters.m` | Wrist inertia/damping/stiffness, continuum geometry, SMA properties, controller gains |
| Trajectory | `src/rehabilitation_trajectory.m` | Ramped sinusoidal target for each movement |
| AAN controller | `src/aan_controller.m` | PID (Kp 2.60, Ki 0.35, Kd 0.075) with anti-windup, scaled by an assist gain that rises with tracking error and patient impairment; torque limited to ±0.22 N·m for safety |
| SMA actuator | `src/sma_actuator_model.m` | First-order thermal model (τ = 0.65 s) and a smooth martensite→austenite phase fraction between 35 °C and 70 °C, giving force and torque through a 25 mm moment arm |
| Patient model | `src/patient_model.m` | Voluntary torque scaled by impairment level, with delay and a periodic disturbance |
| Wrist dynamics | `src/wrist_dynamics_step.m` | Second-order model J·θ̈ + B·θ̇ + K·θ = τ, integrated with a ±35° safety clamp |
| Kinematics | `src/continuum_kinematics.m` | Constant-curvature model of the 80 mm continuum segment (curvature and tip position) |
| Metrics | `src/calculate_metrics.m` | RMSE, steady-state error, overshoot, settling time, response time, peak assist torque |
| Simulink | `create_simulink_model.m`, `sma_wrist_rehabilitation_model.slx` | Architecture-level Simulink model of the same control loop |
| CAD model | `cad/wrist-rehab-sleeve.stl` | Fusion 360 model of the sleeve – opens in 3D on GitHub |


## Results

Full numbers are in [`results/tables/rehabilitation_metrics.csv`](results/tables/rehabilitation_metrics.csv) and every case has two figures in [`results/figures`](results/figures).

| Condition | Tracking RMSE (range across the 4 movements) |
|---|---|
| Healthy | 6.7° – 9.4° |
| Mild impairment | 7.8° – 10.9° |
| Moderate impairment | 9.1° – 12.8° |
| Severe impairment | 10.6° – 15.0° |

![Flexion, moderate impairment](results/figures/03_Flexion_ModerateImpairment_tracking.png)

**What the results show**
- The controller responds within 0.4–1.3 s in every case, with no overshoot.
- Tracking error grows as impairment increases, which is the expected behaviour: the device takes over more of the work.
- The assist torque reaches its ±0.22 N·m safety limit in all 16 cases. That limit, together with the SMA's thermal lag, is the main reason the tracking error stays above 2° (no case settles inside a 2° band in 10 s).

**What I'd change next:** a higher-torque or faster-cooling actuator (for example, more SMA strands or forced-air cooling), gain scheduling per movement, and validating the model against a physical prototype.

## How to run

1. Open MATLAB in this folder.
2. Run `main_run_project.m`. It adds `src/` to the path, runs all 16 cases, writes the metrics CSV and saves the figures to `results/`.
3. Optional: run `create_simulink_model.m` to rebuild the Simulink model.

Tested with MATLAB and Simulink R2024-era releases.

## Repository layout

```
main_run_project.m                  entry point
create_simulink_model.m             builds the Simulink model
sma_wrist_rehabilitation_model.slx  Simulink model
src/                                model, controller and analysis functions
results/figures/                    tracking and SMA plots for all 16 cases + summary
results/tables/                     rehabilitation_metrics.csv
```

## Author

**Sarjil Ahmad** · [LinkedIn](https://www.linkedin.com/in/sarjil-ahmad) · sarjilsajid@gmail.com
