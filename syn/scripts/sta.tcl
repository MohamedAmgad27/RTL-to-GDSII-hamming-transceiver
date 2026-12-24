#===============================================================================
# File    : syn/scripts/sta.tcl
# Purpose : Pre-layout Multi-Corner STA in Synopsys PrimeTime (SS, TT, FF)
#           Course reference: 05_Synthesis_Verification_and_DFT.md (p. 55)
#===============================================================================

set design  "transceiver_top"
set RUN_TAG [expr {[info exists ::env(RUN_TAG)] ? $::env(RUN_TAG) : "baseline"}]
set CORNER  [expr {[info exists ::env(CORNER)]  ? $::env(CORNER)  : "ss0p95vn40c"}]

set sc_dir   "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set nldm_dir "${sc_dir}/lib/Front_End/Liberty/NLDM"
set lib_db   "NangateOpenCellLibrary_${CORNER}.db"

set out_dir "syn/output/${RUN_TAG}"
set rpt_dir "syn/report/${RUN_TAG}/sta_${CORNER}"
file mkdir $rpt_dir

set_app_var search_path    [list . $nldm_dir]
set_app_var target_library [list $lib_db]
set_app_var link_library   [list * $lib_db]

read_verilog ${out_dir}/${design}.v
current_design $design
link

read_sdc ${out_dir}/${design}.sdc
update_timing -full

report_timing -delay_type max -max_paths 10 -significant_digits 4 > ${rpt_dir}/timing_setup.rpt
report_timing -delay_type min -max_paths 10 -significant_digits 4 > ${rpt_dir}/timing_hold.rpt
report_constraint -all_violators                                  > ${rpt_dir}/violators.rpt
report_global_timing                                              > ${rpt_dir}/global_timing.rpt
write_sdf -version 2.1                                            ${rpt_dir}/${design}_${CORNER}.sdf

puts "=== PRE-LAYOUT STA COMPLETE: tag=${RUN_TAG}, corner=${CORNER} ==="
quit
