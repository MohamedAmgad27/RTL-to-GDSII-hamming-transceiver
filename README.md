# RTL-to-GDSII Implementation of a 15-Bit Fixed-Frame Hamming (15,11) Error-Detecting Packet Transceiver

**Ain Shams University — Faculty of Engineering**  
**ECE 413s / CSE 419s (Fall 2026)**

Full end-to-end ASIC implementation—from MATLAB golden modeling and Verilog-2001 RTL through Synopsys logic synthesis, formal verification, multi-corner STA, SDF gate-level simulation, IC Compiler I place-and-route, physical DRC/LVS, RC extraction (SPEF), and final GDSII—targeting the **45 nm Nangate OpenCell / FreePDK45 (10-metal)** library.

- **Final Technical Report:** [`docs/Hamming_Transceiver_Project_Report_v2.0.pdf`](docs/Hamming_Transceiver_Project_Report_v2.0.pdf)

---

## Toolchain

| Stage | Tool |
|---|---|
| Golden Reference Model | MATLAB (Communications Toolbox) |
| RTL & SDF Gate-Level Simulation | ModelSim SE-64 / Vivado xsim |
| Logic Synthesis | Synopsys Design Compiler (`H-2013.03`) |
| Formal Equivalence Checking | Synopsys Formality (`G-2012.06-SP2`) |
| Static Timing Analysis | Synopsys PrimeTime (`G-2012.06-SP2`) |
| Place & Route / RC Extraction / GDSII | Synopsys IC Compiler I (`H-2013.03-ICC`) |
| Physical DRC | Hercules (`verify_drc -ignore_density`) |
| PDK | FreePDK45 / NangateOpenCellLibrary (SS `0.95 V / -40 °C`, TT `1.10 V / 25 °C`, FF `1.25 V / 0 °C`) |

---

## Protocol & Architecture

- **Codeword format:** `{DATA[10:0], P(3), P(2), P(1), P(0)}`
- **Frame format:** Header `15'h7EBE`, Idle `15'h0000`, followed by 15-bit encoded payload (3-cycle end-to-end latency from `tx_start` to `rx_valid`/`rx_error`)
- **Reset & outputs:** Asynchronous active-low reset (`rst_n`); all TX and RX outputs registered
- **Module hierarchy (44 flip-flops, 0 latches):**
  - `transceiver_top` (`rtl/transceiver_top.v`)
    - `u_tx` (`rtl/tx.v`) — 3-state Moore FSM (`TX_IDLE`, `TX_HDR`, `TX_PAYLOAD`), 29 FFs
    - `u_rx` (`rtl/rx.v`) — 3-state FSM (`RX_IDLE`, `RX_PAYLOAD`, `RX_SKIP`), 15 FFs
    - `parity_gen` (`rtl/parity_gen.v`) — shared combinational 4×7-input XOR tree instantiated in both TX and RX

---

## Verified PPA & Signoff Summary

All metrics below are extracted directly from real Synopsys, Hercules, ModelSim, and MATLAB outputs in this repository.

| Metric | Pre-Layout (Synthesis) | Pre-Layout (Clock-Gated) | Post-Layout (`signoff_final`) |
|---|---|---|---|
| Target Clock / Frequency | `0.85 ns` (`1,176.5 MHz`) / `1.00 ns` (`1 GHz`) | `4.00 ns` (`250 MHz`) / `1.00 ns` (`1 GHz`) | `1.00 ns` (`1,000.0 MHz`) |
| Effective Slow-Corner f<sub>max</sub> | `1,185.0 MHz` (`0.85 ns`, WNS `+0.0061 ns`) | `1,000.0 MHz` (`1.00 ns` + CG) | **`1,202.6 MHz`** (`+11.1%` vs. WLM) |
| Slow STA (SS `0.95 V / -40 °C`, Setup/Hold) | `+0.0788 / -0.0075 ns` (`1.0 ns`) | `+2.4788 / +0.0382 ns` (`4.0 ns`) | **`+0.1685 / +0.0051 ns`** (PASS) |
| Typical STA (TT `1.10 V / 25 °C`, Setup/Hold) | `+0.0251 / +0.0153 ns` (`1.0 ns`) | `+0.8283 / +0.0411 ns` (`4.0 ns`) | `+0.1271 / -0.0010 ns` |
| Fast STA (FF `1.25 V / 0 °C`, Setup/Hold) | `+0.1825 / +0.0127 ns` (`1.0 ns`) | `+0.8672 / +0.0127 ns` (`4.0 ns`) | **`+0.3026 / +0.0085 ns`** (PASS) |
| Min Power (`250 MHz`, SS) | `85.11 µW` | **`65.37 µW`** (`-23.2%`, 2 ICGs, 22/44 FFs gated) | — |
| Total Power (`1.0 GHz`, SS) | `335.29 µW` | `258.07 µW` (`-23.0%`) | `395.79 µW` (`297.02 µW` w/ CG) |
| Standard-Cell Area | `394.21 µm²` (`398.20 µm²` @ `0.85 ns`) | `355.38 µm²` (`-9.9%`) | `472.68 µm²` (243 cells) |
| Core Area / Pre-Fill Utilization | — | — | `22.61 × 22.40 µm` (`506.46 µm²`, **93.33%**, 16 rows) |
| Die Area | — | — | `27.61 × 27.40 µm` (**`756.51 µm²`**) |
| Wirelength / Vias | WLM `5K_hvratio_1_1` | WLM `5K_hvratio_1_1` | `1,875 µm` (`M1–M5`, `M6–M10` unused), `1,490` vias |
| SPEF RC Annotation | — | — | **100%** (`257 / 257` nets) |
| Physical Verification | — | — | Zroute `0` DRC / `0` opens · Hercules `0` DRC (`-ignore_density`) · LVS `0` shorts |
| Formality Equivalence | `SUCCEEDED` (**73/73**) | `SUCCEEDED` (**73/73**) | `SUCCEEDED` (**73/73**) |
| ModelSim SDF GLS | `PASS` (`7,509` checks, `0` errors, `4,253/4,253` MATLAB) | Verified via FM + STA | `PASS` (`7,509` checks, `0` errors, `4,253/4,253` MATLAB) |

*Note: `signoff_final` uses `fmax_1.00`, `CORE_UTIL=0.76`, `IO2CORE=2.5 µm`. Both signoff corners—worst-case setup (SS) and worst-case hold (FF)—pass with strictly positive slack; TT hold (`-1.0 ps`) occurs under a 50 ps hold uncertainty.*

---

## Visual Highlights

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/figures/dv_01_top.png" alt="Design Vision Top-Level Schematic" width="100%"><br>
      <sub><b>Design Vision</b> — Synthesized top-level schematic (<code>transceiver_top</code>)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/figures/icc_05_routed.png" alt="IC Compiler I Final Routed Layout" width="100%"><br>
      <sub><b>IC Compiler I</b> — Routed <code>signoff_final</code> layout (93.33% util, M1–M5, 0 DRC/LVS)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/figures/fm_01_signoff_clean.png" alt="Formality Verification Succeeded" width="100%"><br>
      <sub><b>Formality</b> — Post-layout equivalence succeeded (73/73 points)</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/figures/modelsim_gls_wave_cropped.png" alt="ModelSim Post-Layout SDF GLS Waveform" width="100%"><br>
      <sub><b>ModelSim SE-64</b> — Post-layout SDF GLS waveform (4,253/4,253 MATLAB match)</sub>
    </td>
  </tr>
</table>

---

## Repository Structure

```text
.
├── Makefile          # Unified one-command RTL-to-GDSII flow (Bonus 2)
├── rtl/              # Synthesizable Verilog-2001 RTL (parity_gen, tx, rx, transceiver_top)
├── tb/               # Self-checking testbenches for all 4 modules
├── matlab/           # Golden reference model & automated vector comparison (compare_results.m)
├── sim/              # Golden vectors, GLS runner script (run_gls.sh), simulation logs
├── syn/              # Design Compiler scripts, parameterized SDC (cons.tcl), outputs & reports
├── formal/           # Formality equivalence scripts & signoff status reports
├── pnr/              # IC Compiler I scripts, post-layout STA, SPEF/DEF/SDF/GDSII & reports
├── reports/          # Part I & II MATLAB verification plots
└── docs/             # Final report PDF (v2.0), FSM/waveform images, EDA GUI screenshots
```

---

## Quick Start (One-Command Flow)

Run inside a Linux environment with the Synopsys EDA suite and ModelSim SE-64 installed (paths configured at the top of `Makefile`):

```bash
# Run the full RTL-to-GDSII flow end-to-end
make all

# Or run individual stages
make dirs          # Create output/report/log directories
make matlab        # Run MATLAB/Octave golden model (or verify pre-generated 4,253 vectors)
make sim_rtl       # Run RTL simulation in ModelSim + automated 4,253-vector MATLAB diff check
make syn           # Design Compiler synthesis (ungated)
make power         # Design Compiler clock-gated synthesis (-gate_clock)
make formal        # Formality RTL vs. gate-level equivalence check
make gls           # Pre-layout ModelSim SDF GLS + MATLAB vector diff
make sta           # Pre-layout 3-corner PrimeTime STA (SS, TT, FF)
make pnr           # IC Compiler I PnR + DRC/LVS + SPEF extraction + GDSII
make post_sta      # Post-layout 3-corner PrimeTime STA with SPEF
make post_formal   # Post-layout Formality (RTL vs. routed netlist)
make post_gls      # Post-layout ModelSim SDF GLS + MATLAB vector diff
make summary       # Print consolidated PPA & signoff summary
make clean         # Remove generated build artifacts and logs
```

Override flow parameters on the command line without editing scripts:

```bash
make syn CLK_PERIOD=0.85 RUN_TAG=fmax_0.85
make pnr RUN_TAG=fmax_1.00 PNR_TAG=signoff_final CORE_UTIL=0.76 IO2CORE=2.5
```

---

## Team Members

| # | Name | Student ID |
|---|---|---|
| 1 | Omar Sherif | 2300212 |
| 2 | Ahmed Hossam | 2300043 |
| 3 | Eslam Waleed | 2300022 |
| 4 | Mohamed Amgad | 2300459 |
