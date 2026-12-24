#===============================================================================
# Makefile : One-Command RTL-to-GDSII Flow for Hamming (15,11) Transceiver
# Course   : Ain Shams University — ECE 413s / CSE 419s (Bonus 2 Deliverable)
#
# Usage:
#   make dirs        - Create clean directory structure
#   make sim_rtl     - Run RTL simulation of all 4 testbenches in ModelSim
#   make syn         - Run baseline & max-freq synthesis in Design Compiler
#   make power       - Run clock-gated low-power synthesis (-gate_clock)
#   make formal      - Run Formality RTL vs gate-level equivalence check
#   make gls         - Run Gate-Level Simulation with SDF + 4,253 MATLAB vectors
#   make sta         - Run pre-layout multi-corner PrimeTime STA (SS, TT, FF)
#   make pnr         - Run IC Compiler I Place & Route + DRC/LVS + SPEF + GDSII
#   make post_sta    - Run post-layout multi-corner PrimeTime STA with SPEF
#   make post_formal - Run Formality RTL vs post-layout netlist check
#   make post_gls    - Run post-layout GLS with post-route SDF + MATLAB vectors
#   make summary     - Print consolidated PPA & signoff summary
#   make all         - Execute full RTL-to-GDSII flow end-to-end
#   make clean       - Remove generated build artifacts and logs
#===============================================================================

SHELL := /bin/bash

export SNPSLMD_LICENSE_FILE := /usr/synopsys/synopsys.dat
export LM_LICENSE_FILE      := /usr/MentorGraphics/modelsim6/license.dat
export PATH := /usr/synopsys/H-2013.03/bin:/usr/synopsys/Formality/bin:/usr/synopsys/PrimeTime/bin:/usr/synopsys/VCS-mx/bin:/usr/MentorGraphics/modelsim6/modeltech/bin:$(PATH)

CLK_PERIOD     ?= 1.00
IO_DELAY_RATIO ?= 0.20
RUN_TAG        ?= fmax_1.00_cg
PNR_TAG        ?= signoff_cg_u80
CORE_UTIL      ?= 0.80
IO2CORE        ?= 3.0
CORNERS        := ss0p95vn40c tt1p1v25c ff1p25v0c

.PHONY: all dirs sim_rtl syn power formal gls sta pnr post_sta post_formal post_gls summary clean

all: dirs syn power formal gls sta pnr post_sta post_formal post_gls summary

dirs:
	@mkdir -p syn/output syn/report syn/work formal/report pnr/output pnr/report sim logs

sim_rtl: dirs
	@echo ">>> [Part II] Running RTL Simulation in ModelSim"
	rm -rf sim/rtl_work && vlib sim/rtl_work
	vlog -work sim/rtl_work rtl/parity_gen.v rtl/tx.v rtl/rx.v rtl/transceiver_top.v tb/tb_transceiver_top.v
	vsim -c -lib sim/rtl_work +VECFILE=sim/matlab_vectors.txt tb_transceiver_top -do "run -all; quit -f"

syn: dirs
	@echo ">>> [Part III] Running Design Compiler Synthesis (tag=$(RUN_TAG), Tclk=$(CLK_PERIOD)ns)"
	CLK_PERIOD=$(CLK_PERIOD) IO_DELAY_RATIO=$(IO_DELAY_RATIO) RUN_TAG=$(RUN_TAG) GATE_CLOCK=0 \
		dc_shell -f syn/scripts/syn.tcl | tee logs/syn_$(RUN_TAG).log

power: dirs
	@echo ">>> [Part III] Running Clock-Gated Synthesis (tag=$(RUN_TAG), Tclk=$(CLK_PERIOD)ns)"
	CLK_PERIOD=$(CLK_PERIOD) IO_DELAY_RATIO=$(IO_DELAY_RATIO) RUN_TAG=$(RUN_TAG) GATE_CLOCK=1 \
		dc_shell -f syn/scripts/syn.tcl | tee logs/syn_$(RUN_TAG)_cg.log

formal: dirs
	@echo ">>> [Part III] Running Formality Equivalence Check (tag=$(RUN_TAG))"
	RUN_TAG=$(RUN_TAG) fm_shell -f formal/scripts/fm.tcl | tee logs/formal_$(RUN_TAG).log

gls: dirs
	@echo ">>> [Part III] Running Gate-Level Simulation with SDF + 4,253 MATLAB vectors"
	RUN_TAG=$(RUN_TAG) bash sim/run_gls.sh | tee logs/gls_$(RUN_TAG).log

sta: dirs
	@for c in $(CORNERS); do \
		echo ">>> [Part III] Running Pre-Layout PrimeTime STA (corner=$$c)"; \
		RUN_TAG=$(RUN_TAG) CORNER=$$c pt_shell -f syn/scripts/sta.tcl | tee logs/sta_$(RUN_TAG)_$$c.log; \
	done

pnr: dirs
	@echo ">>> [Part IV] Running IC Compiler Place & Route (tag=$(PNR_TAG), util=$(CORE_UTIL))"
	RUN_TAG=$(RUN_TAG) PNR_TAG=$(PNR_TAG) CORE_UTIL=$(CORE_UTIL) IO2CORE=$(IO2CORE) \
		icc_shell -f pnr/scripts/pnr.tcl | tee logs/pnr_$(PNR_TAG).log

post_sta: dirs
	@for c in $(CORNERS); do \
		echo ">>> [Part IV] Running Post-Layout PrimeTime STA with SPEF (corner=$$c)"; \
		RUN_TAG=$(RUN_TAG) PNR_TAG=$(PNR_TAG) CORNER=$$c pt_shell -f pnr/scripts/post_sta.tcl | tee logs/post_sta_$(PNR_TAG)_$$c.log; \
	done

post_formal: dirs
	@echo ">>> [Part IV] Running Post-Layout Formality (RTL vs $(PNR_TAG))"
	RUN_TAG=post_$(PNR_TAG) IMPL_V=pnr/output/$(PNR_TAG)/transceiver_top_icc_nopg.v SVF_F=syn/output/$(RUN_TAG)/transceiver_top.svf \
		fm_shell -f formal/scripts/fm.tcl | tee logs/formal_post_$(PNR_TAG).log

post_gls: dirs
	@echo ">>> [Part IV] Running Post-Layout GLS with Post-Route SDF + 4,253 MATLAB vectors"
	RUN_TAG=post_$(PNR_TAG) NETLIST=pnr/output/$(PNR_TAG)/transceiver_top_icc_nopg.v SDF_FILE=pnr/output/$(PNR_TAG)/transceiver_top_post.sdf \
		bash sim/run_gls.sh | tee logs/gls_post_$(PNR_TAG).log

summary:
	@echo "=== CONSOLIDATED PPA & SIGNOFF SUMMARY ==="
	@grep -h "STA_SUMMARY" logs/sta_$(RUN_TAG)_*.log logs/post_sta_$(PNR_TAG)_*.log 2>/dev/null || true
	@grep -E "Status:|Passing Points:|Failing Points:" formal/report/$(RUN_TAG)/formality_status.rpt formal/report/post_$(PNR_TAG)/formality_status.rpt 2>/dev/null || true
	@grep -E "TOTAL VIOLATIONS|Total number of open nets|Total SHORT Nets|Core Size|Chip Size|Std cells utilization" pnr/report/$(PNR_TAG)/drc_final.rpt pnr/report/$(PNR_TAG)/lvs.rpt pnr/report/$(PNR_TAG)/pnr_physical_prefill.rpt 2>/dev/null || true

clean:
	rm -rf syn/output syn/report syn/work formal/report pnr/output pnr/report pnr/mw_* \
		sim/gls_* sim/rtl_work logs *.log *.svf command.log default.svf filenames.log alib-52
