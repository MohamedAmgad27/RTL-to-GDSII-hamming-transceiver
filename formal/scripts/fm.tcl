#===============================================================================
# File    : formal/scripts/fm.tcl
# Purpose : Synopsys Formality equivalence check (RTL vs Gate-Level Netlist)
#           Course reference: 05_Synthesis_Verification_and_DFT.md (p. 57)
#===============================================================================

set design  "transceiver_top"
set RUN_TAG [expr {[info exists ::env(RUN_TAG)] ? $::env(RUN_TAG) : "baseline"}]
set CORNER  [expr {[info exists ::env(CORNER)]  ? $::env(CORNER)  : "ss0p95vn40c"}]
set IMPL_V  [expr {[info exists ::env(IMPL_V)]  ? $::env(IMPL_V)  : "syn/output/${RUN_TAG}/${design}.v"}]
set SVF_F   [expr {[info exists ::env(SVF_F)]   ? $::env(SVF_F)   : "syn/output/${RUN_TAG}/${design}.svf"}]

set sc_dir   "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set nldm_dir "${sc_dir}/lib/Front_End/Liberty/NLDM"
set lib_db   "NangateOpenCellLibrary_${CORNER}.db"

set rpt_dir "formal/report/${RUN_TAG}"
file mkdir $rpt_dir

set_app_var search_path [list . $nldm_dir]
set_app_var synopsys_auto_setup true

if {[file exists $SVF_F]} {
    set_svf $SVF_F
}

read_db -technology_library [list $lib_db]

# Reference design (Golden RTL)
read_verilog -container r [list \
    rtl/parity_gen.v \
    rtl/tx.v \
    rtl/rx.v \
    rtl/transceiver_top.v \
]
set_top r:/WORK/${design}

# Implementation design (Synthesized or Post-PnR gate-level netlist)
read_verilog -container i $IMPL_V
set_top i:/WORK/${design}

# Match & Verify
match
report_matched_points   > ${rpt_dir}/matched_points.rpt
report_unmatched_points > ${rpt_dir}/unmatched_points.rpt

set verified [verify]
report_status           > ${rpt_dir}/formality_status.rpt
report_failing_points   > ${rpt_dir}/failing_points.rpt

if {$verified == 1} {
    puts "=== FORMALITY VERIFICATION SUCCEEDED (${RUN_TAG}) ==="
} else {
    puts "=== FORMALITY VERIFICATION FAILED (${RUN_TAG}) ==="
    exit 1
}
quit
