#!/bin/bash
#===============================================================================
# File    : sim/run_gls.sh
# Purpose : Gate-Level Simulation with SDF back-annotation & MATLAB vector check
#           Reuses Part II tb_transceiver_top.v + 4,253 MATLAB vectors
#===============================================================================
set -e

RUN_TAG="${RUN_TAG:-baseline}"
NETLIST="${NETLIST:-syn/output/${RUN_TAG}/transceiver_top.v}"
SDF_FILE="${SDF_FILE:-syn/output/${RUN_TAG}/transceiver_top.sdf}"
STDCELL_V="/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
OUT_DIR="sim/gls_${RUN_TAG}"

mkdir -p "$OUT_DIR"

export PATH="/usr/synopsys/VCS-mx/bin:/usr/MentorGraphics/modelsim6/modeltech/bin:$PATH"
export SNPSLMD_LICENSE_FILE="/usr/synopsys/synopsys.dat"
export LM_LICENSE_FILE="/usr/MentorGraphics/modelsim6/license.dat"

echo "=== GLS (${RUN_TAG}) ==="
echo "Netlist : $NETLIST"
echo "SDF     : $SDF_FILE"

if command -v vsim >/dev/null 2>&1; then
    echo "Using ModelSim (vsim)..."
    rm -rf "${OUT_DIR}/work"
    vlib "${OUT_DIR}/work"
    vlog -work "${OUT_DIR}/work" "$STDCELL_V" "$NETLIST" tb/tb_transceiver_top.v > "${OUT_DIR}/compile.log" 2>&1
    vsim -c -lib "${OUT_DIR}/work" \
        -sdfmax "/tb_transceiver_top/dut=${SDF_FILE}" \
        -t 1ps \
        +VECFILE=sim/matlab_vectors.txt \
        tb_transceiver_top \
        -do "run -all; quit -f" | tee "${OUT_DIR}/gls_sim.log"
    if [ -f rtl_results.txt ]; then
        mv rtl_results.txt "${OUT_DIR}/gls_results.txt"
        if diff -q sim/matlab_vectors.txt "${OUT_DIR}/gls_results.txt" >/dev/null; then
            echo "=== GLS MATLAB VECTOR COMPARISON: PASS (4253/4253 IDENTICAL) ===" | tee -a "${OUT_DIR}/gls_sim.log"
        else
            echo "=== GLS MATLAB VECTOR COMPARISON: MISMATCH ===" | tee -a "${OUT_DIR}/gls_sim.log"
            exit 1
        fi
    fi
elif command -v vcs >/dev/null 2>&1; then
    echo "Using Synopsys VCS..."
    vcs -full64 +v2k -timescale=1ns/1ps +neg_tchk \
        -sdf max:tb_transceiver_top.dut:"$SDF_FILE" \
        "$STDCELL_V" "$NETLIST" tb/tb_transceiver_top.v \
        -o "${OUT_DIR}/simv" > "${OUT_DIR}/compile.log" 2>&1
    "${OUT_DIR}/simv" +VECFILE=sim/matlab_vectors.txt | tee "${OUT_DIR}/gls_sim.log"
    if [ -f rtl_results.txt ]; then
        mv rtl_results.txt "${OUT_DIR}/gls_results.txt"
        diff -q sim/matlab_vectors.txt "${OUT_DIR}/gls_results.txt"
    fi
else
    echo "ERROR: Neither vsim nor vcs found on PATH."
    exit 1
fi
