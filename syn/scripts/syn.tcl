#===============================================================================
# File    : syn/scripts/syn.tcl
# Purpose : Synopsys Design Compiler synthesis script for transceiver_top
#           Course reference: 04_Synthesis.md (pp. 84-85), 05_Synthesis_Verification_and_DFT.md (p. 57)
#
# Environment overrides (optional):
#   CLK_PERIOD      (default: 4.0 ns)
#   IO_DELAY_RATIO  (default: 0.20)
#   CORNER          (default: ss0p95vn40c | tt1p1v25c | ff1p25v0c)
#   GATE_CLOCK      (default: 0 | 1 to enable compile -gate_clock)
#   MAP_EFFORT      (default: medium | high)
#   RUN_TAG         (default: baseline)
#===============================================================================

set design "transceiver_top"

set CLK_PERIOD      [expr {[info exists ::env(CLK_PERIOD)]      ? $::env(CLK_PERIOD)      : 4.0}]
set IO_DELAY_RATIO  [expr {[info exists ::env(IO_DELAY_RATIO)]  ? $::env(IO_DELAY_RATIO)  : 0.20}]
set CORNER          [expr {[info exists ::env(CORNER)]          ? $::env(CORNER)          : "ss0p95vn40c"}]
set GATE_CLOCK      [expr {[info exists ::env(GATE_CLOCK)]      ? $::env(GATE_CLOCK)      : 0}]
set MAP_EFFORT      [expr {[info exists ::env(MAP_EFFORT)]      ? $::env(MAP_EFFORT)      : "high"}]
set RUN_TAG         [expr {[info exists ::env(RUN_TAG)]         ? $::env(RUN_TAG)         : "baseline"}]

set sc_dir   "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set nldm_dir "${sc_dir}/lib/Front_End/Liberty/NLDM"
set lib_db   "NangateOpenCellLibrary_${CORNER}.db"

set out_dir  "syn/output/${RUN_TAG}"
set rpt_dir  "syn/report/${RUN_TAG}"
file mkdir $out_dir $rpt_dir syn/work

# Library setup
set_app_var search_path    [list . $nldm_dir]
set_app_var target_library [list $lib_db]
set_app_var link_library   [list * $lib_db]
define_design_lib WORK -path syn/work

# Record guidance file for Formality formal verification
set_svf ${out_dir}/${design}.svf

# 1. Analyze & Elaborate RTL
analyze -library WORK -format verilog [list \
    rtl/parity_gen.v \
    rtl/tx.v \
    rtl/rx.v \
    rtl/transceiver_top.v \
]
elaborate $design -library WORK
current_design $design
link

# Structural check before synthesis
check_design > ${rpt_dir}/check_design.rpt

# 2. Apply Timing & Environmental Constraints
source syn/cons/cons.tcl
report_clock > ${rpt_dir}/clock.rpt
check_timing > ${rpt_dir}/check_timing.rpt

# 3. Synthesize (Compile)
if {$GATE_CLOCK == 1} {
    set_clock_gating_style -minimum_bitwidth 3 -sequential_cell latch
    compile -map_effort $MAP_EFFORT -gate_clock
    report_clock_gating > ${rpt_dir}/clock_gating.rpt
} else {
    compile -map_effort $MAP_EFFORT
}

# 4. Generate Reports
report_area   -hierarchy                  > ${rpt_dir}/synth_area.rpt
report_cell                               > ${rpt_dir}/synth_cells.rpt
report_qor                                > ${rpt_dir}/synth_qor.rpt
report_resources                          > ${rpt_dir}/synth_resources.rpt
report_timing -delay_type max -max_paths 10 -significant_digits 4 > ${rpt_dir}/synth_timing_setup.rpt
report_timing -delay_type min -max_paths 10 -significant_digits 4 > ${rpt_dir}/synth_timing_hold.rpt
report_power  -hierarchy                  > ${rpt_dir}/synth_power.rpt
report_constraint -all_violators          > ${rpt_dir}/synth_violators.rpt

# 5. Clean Names & Write Synthesis Outputs
define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri   true
set verilogout_equation false

write_sdc -version 1.9                           ${out_dir}/${design}.sdc
write -hierarchy -format verilog -output         ${out_dir}/${design}.v
write -hierarchy -format ddc     -output         ${out_dir}/${design}.ddc
write_sdf -version 2.1                           ${out_dir}/${design}.sdf

set_svf -off
puts "=== SYNTHESIS COMPLETE: tag=${RUN_TAG}, corner=${CORNER}, Tclk=${CLK_PERIOD} ns, gate_clock=${GATE_CLOCK} ==="
quit
