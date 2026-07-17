# AI-Accelerated UART Verification Framework

> A Hardware-Software Co-Simulation framework for verifying RTL (SystemVerilog) designs using Deep Learning.

This project bridges the gap between **deterministic digital logic** and **stochastic physical channel noise** by injecting AI-generated waveforms directly into a Verilator simulation environment via the SystemVerilog Direct Programming Interface (DPI).

It specifically verifies a **UART Transceiver (TX/RX)**, utilizing a **Conditional Variational Autoencoder (CVAE)** to model real-world signal integrity issues, such as capacitive charging/discharging transients and voltage fluctuations.

---

## Table of Contents

- [System Architecture: CVAE-in-the-Loop](#system-architecture-cvae-in-the-loop)
  - [The Conditional Variational Autoencoder (CVAE)](#the-conditional-variational-autoencoder-cvae)
  - [Hardware Physics Simulation: Charging & Discharging](#hardware-physics-simulation-charging--discharging)
  - [DPI Memory Bridge](#dpi-memory-bridge)
- [Prerequisites](#prerequisites)
- [Running the Verification Suite](#running-the-verification-suite)
- [Verification Metrics](#verification-metrics)

---

## System Architecture: CVAE-in-the-Loop

Traditional verification relies on idealized test vectors or basic randomized delays. This testbench instead employs a deep learning model to generate **high-fidelity, continuous-time analog representations** of digital bits.

### The Conditional Variational Autoencoder (CVAE)

The core of the analog signal simulation is an **ONNX-exported CVAE decoder**. The model architecture expects two inputs to generate a **640-point time-series waveform**:

| Input | Dimensionality | Description |
|---|---|---|
| **Condition Vector** ($c$) | 8-dimensional | A one-hot encoded vector representing the target byte (the "ideal" digital data). Deterministically guides the model to produce the correct bit sequence. |
| **Latent Vector** ($z$) | 16-dimensional | Populated with random values drawn from a uniform distribution using a C++ Mersenne Twister (`std::mt19937`). |

### Hardware Physics Simulation: Charging & Discharging

One of the primary advantages of using this CVAE model is its ability to accurately simulate the **RC charging and discharging transients** that occur during bit switching on a physical copper wire.

When a signal transitions from Logic `0` to Logic `1`, the voltage does not change instantaneously — the CVAE dynamically generates these analog transition slopes.

Through this co-simulation, the testbench mathematically validates a fundamental principle of robust UART design:

> **The optimal sampling point is the exact midpoint of the oversampled period.**

Because the model injects realistic transition noise and voltage instability at the boundaries of the bit period, the receiver will fail if it samples too close to the edge. The verification suite proves that sampling at the **8th interval** — the exact midpoint of the **16 `s_ticks`** — provides the maximum safety margin against physical signal degradation, ensuring reliable data recovery.

### DPI Memory Bridge

To achieve high-speed simulation without file I/O bottlenecks, the framework uses a **Zero-Copy Memory Bridge**:

1. The SystemVerilog driver halts the simulation clock and calls the C++ DPI function.
2. The C++ environment dynamically runs the ONNX inference model.
3. The C++ code writes the 640-point floating-point waveform directly into the Verilator simulator's allocated RAM.
4. The SystemVerilog driver resumes, processing the waveform to stress-test the RTL receiver's sampling logic and phase alignment.

---

## Prerequisites

| Requirement | Detail |
|---|---|
| **OS** | Linux (Ubuntu / WSL2) |
| **Simulator** | Verilator `5.05` (strict version requirement) |
| **AI Runtime** | ONNX Runtime C++ API (`v1.16.1` or compatible) |
| **Compilers** | GCC / G++, Make |

---

## Running the Verification Suite

The repository is divided into **Transmitter (TX)** and **Receiver (RX)** verification environments. Dedicated bash scripts handle the compilation, linking of the ONNX libraries, and execution of the Verilator binaries.

### 1. AI-Accelerated RX Simulation

The receiver testbench is the primary AI-integrated environment. It utilizes the CVAE model to generate noisy analog signals and drives them into the UART RX pin, ensuring the receiver logic can correctly sample and recover data despite signal transients.

```bash
./bash_rx
```

### 2. Standard TX Simulation

The transmitter testbench verifies the parallel-to-serial conversion, baud rate generation, and framing logic of the UART TX module.

```bash
./bash_tx
```

---

## Verification Metrics

The framework utilizes Verilator's native coverage analysis tools. Below is the current coverage summary for the UART TX module:

| Metric | Coverage | Status |
|---|---|---|
| Toggle | 100.0% (134/134)
| Covergroup | 100.0% (3/3) 
| Branch | 73.8% (31/42)
| Line | 53.7% (36/67)
| Expr | 18.2% (2/11) 

> **Note:** FSM State and FSM Arc coverage metrics are omitted from this summary, as they are intentionally bypassed in the current TX verification plan.
