#===============================================================================
# Makefile : One-Command RTL-to-GDSII Flow for Hamming (15,11) Transceiver
# Course   : Ain Shams University — ECE 413s / CSE 419s (Bonus 2 Deliverable)
#
# Usage:
#   make dirs       - Create clean directory structure
#   make syn        - Run baseline synthesis in Design Compiler
#   make power      - Run clock-gated low-power synthesis
#   make formal     - Run Formality RTL vs gate-level equivalence check
#   make gls        - Run Gate-Level Simulation with SDF + 4,253 MATLAB vectors
#   make sta        - Run pre-layout multi-corner PrimeTime STA (SS, TT, FF)
#   make pnr        - Run IC Compiler I Place & Route + DRC/LVS + SPEF + GDSII
#   make post_sta   - Run post-layout multi-corner PrimeTime STA with SPEF
#   make all        - Execute full Part III + Part IV flow end-to-end
#   make clean      - Remove generated build artifacts and logs
#===============================================================================

SHELL := /bin/bash

export SNPSLMD_LICENSE_FILE := /usr/synopsys/synopsys.dat
export LM_LICENSE_FILE      := /usr/MentorGraphics/modelsim6/license.dat
export PATH := /usr/synopsys/H-2013.03/bin:/usr/synopsys/Formality/bin:/usr/synopsys/PrimeTime/bin:/usr/synopsys/VCS-mx/bin:/usr/MentorGraphics/modelsim6/modeltech/bin:$(PATH)

CLK_PERIOD     ?= 4.0
IO_DELAY_RATIO ?= 0.20
RUN_TAG        ?= baseline
PNR_TAG        ?= util70
CORE_UTIL      ?= 0.70
CORNERS        := ss0p95vn40c tt1p1v25c ff1p25v0c

.PHONY: all dirs syn power formal gls sta pnr post_sta clean

all: dirs syn power formal gls sta pnr post_sta

dirs:
	@mkdir -p syn/output syn/report syn/work formal/report pnr/output pnr/report sim logs

syn: dirs
	@echo ">>> [Part III] Running Design Compiler Synthesis (tag=$(RUN_TAG), Tclk=$(CLK_PERIOD)ns)"
	CLK_PERIOD=$(CLK_PERIOD) IO_DELAY_RATIO=$(IO_DELAY_RATIO) RUN_TAG=$(RUN_TAG) GATE_CLOCK=0 \
		dc_shell -f syn/scripts/syn.tcl | tee logs/syn_$(RUN_TAG).log

power: dirs
	@echo ">>> [Part III] Running Clock-Gated Min-Power Synthesis"
	CLK_PERIOD=$(CLK_PERIOD) IO_DELAY_RATIO=$(IO_DELAY_RATIO) RUN_TAG=$(RUN_TAG)_cg GATE_CLOCK=1 \
		dc_shell -f syn/scripts/syn.tcl | tee logs/syn_$(RUN_TAG)_cg.log

formal: dirs
	@echo ">>> [Part III] Running Formality Equivalence Check (tag=$(RUN_TAG))"
	RUN_TAG=$(RUN_TAG) fm_shell -f formal/scripts/fm.tcl | tee logs/formal_$(RUN_TAG).log

gls: dirs
	@echo ">>> [Part III] Running Gate-Level Simulation with SDF + MATLAB vectors"
	RUN_TAG=$(RUN_TAG) bash sim/run_gls.sh | tee logs/gls_$(RUN_TAG).log

sta: dirs
	@for c in $(CORNERS); do \
		echo ">>> [Part III] Running Pre-Layout PrimeTime STA (corner=$$c)"; \
		RUN_TAG=$(RUN_TAG) CORNER=$$c pt_shell -f syn/scripts/sta.tcl | tee logs/sta_$(RUN_TAG)_$$c.log; \
	done

pnr: dirs
	@echo ">>> [Part IV] Running IC Compiler Place & Route (tag=$(PNR_TAG), util=$(CORE_UTIL))"
	RUN_TAG=$(RUN_TAG) PNR_TAG=$(PNR_TAG) CORE_UTIL=$(CORE_UTIL) \
		icc_shell -f pnr/scripts/pnr.tcl | tee logs/pnr_$(PNR_TAG).log

post_sta: dirs
	@for c in $(CORNERS); do \
		echo ">>> [Part IV] Running Post-Layout PrimeTime STA with SPEF (corner=$$c)"; \
		RUN_TAG=$(RUN_TAG) PNR_TAG=$(PNR_TAG) CORNER=$$c pt_shell -f pnr/scripts/post_sta.tcl | tee logs/post_sta_$(PNR_TAG)_$$c.log; \
	done

clean:
	rm -rf syn/output syn/report syn/work formal/report pnr/output pnr/report pnr/mw_* \
		sim/gls_* logs *.log *.svf command.log default.svf filenames.log alib-52
