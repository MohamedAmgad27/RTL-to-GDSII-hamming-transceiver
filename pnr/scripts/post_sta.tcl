#===============================================================================
# File    : pnr/scripts/post_sta.tcl
# Purpose : Post-layout Multi-Corner STA in Synopsys PrimeTime with SPEF
#           Reports exact Setup & Hold WNS and parasitic annotation coverage.
#===============================================================================

set design  "transceiver_top"
set RUN_TAG [expr {[info exists ::env(RUN_TAG)] ? $::env(RUN_TAG) : "fmax_1.00_cg"}]
set PNR_TAG [expr {[info exists ::env(PNR_TAG)] ? $::env(PNR_TAG) : "signoff_cg_u80"}]
set CORNER  [expr {[info exists ::env(CORNER)]  ? $::env(CORNER)  : "ss0p95vn40c"}]

set sc_dir   "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set nldm_dir "${sc_dir}/lib/Front_End/Liberty/NLDM"
set lib_db   "NangateOpenCellLibrary_${CORNER}.db"

set pnr_out  "pnr/output/${PNR_TAG}"
set rpt_dir  "pnr/report/${PNR_TAG}/post_sta_${CORNER}"
file mkdir $rpt_dir

set_app_var search_path    [list . $nldm_dir]
set_app_var target_library [list $lib_db]
set_app_var link_library   [list * $lib_db]

read_verilog ${pnr_out}/${design}_icc_nopg.v
current_design $design
link

read_sdc syn/output/${RUN_TAG}/${design}.sdc
set_propagated_clock [get_clocks clk]
if {[string match "ff*" $CORNER]} {
    read_parasitics -format spef ${pnr_out}/${design}.spef.min
} else {
    read_parasitics -format spef ${pnr_out}/${design}.spef.max
}

update_timing -full

report_annotated_parasitics -check -internal_nets -boundary_nets                                                                                   > ${rpt_dir}/parasitics.rpt
report_timing -delay_type max -slack_lesser_than 100.0 -max_paths 10 -transition_time -nets -input_pins -capacitance -nosplit -significant_digits 4 > ${rpt_dir}/timing_setup.rpt
report_timing -delay_type min -slack_lesser_than 100.0 -max_paths 10 -transition_time -nets -input_pins -capacitance -nosplit -significant_digits 4 > ${rpt_dir}/timing_hold.rpt
report_constraint -all_violators -nosplit                                                                                                           > ${rpt_dir}/violators.rpt
report_global_timing                                                                                                                                > ${rpt_dir}/global_timing.rpt
report_power -hierarchy                                                                                                                             > ${rpt_dir}/power.rpt

set sp [get_timing_paths -delay_type max -nworst 1]
set hp [get_timing_paths -delay_type min -nworst 1]
set sw [get_attribute $sp slack]
set hw [get_attribute $hp slack]
puts [format "POST_STA_SUMMARY | pnr=%-14s | corner=%-11s | setup=%+.4f ns | hold=%+.4f ns" $PNR_TAG $CORNER $sw $hw]
quit
