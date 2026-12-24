#===============================================================================
# File    : syn/scripts/sta.tcl
# Purpose : Pre-layout Multi-Corner STA in Synopsys PrimeTime (SS, TT, FF)
#           Reports exact Setup & Hold WNS (positive or negative) per corner.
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

report_timing -delay_type max -slack_lesser_than 100.0 -max_paths 10 -transition_time -nets -input_pins -capacitance -nosplit -significant_digits 4 > ${rpt_dir}/timing_setup.rpt
report_timing -delay_type min -slack_lesser_than 100.0 -max_paths 10 -transition_time -nets -input_pins -capacitance -nosplit -significant_digits 4 > ${rpt_dir}/timing_hold.rpt
report_constraint -all_violators -nosplit                                                                                                           > ${rpt_dir}/violators.rpt
report_global_timing                                                                                                                                > ${rpt_dir}/global_timing.rpt
write_sdf -version 2.1                                                                                                                              ${rpt_dir}/${design}_${CORNER}.sdf

set sp [get_timing_paths -delay_type max -nworst 1]
set hp [get_timing_paths -delay_type min -nworst 1]
set sw [get_attribute $sp slack]
set hw [get_attribute $hp slack]
puts [format "STA_SUMMARY | tag=%-12s | corner=%-11s | setup=%+.4f ns | hold=%+.4f ns" $RUN_TAG $CORNER $sw $hw]
quit
