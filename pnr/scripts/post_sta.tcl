#===============================================================================
# File    : pnr/scripts/post_sta.tcl
# Purpose : Post-layout Multi-Corner STA in Synopsys PrimeTime with SPEF
#           Course reference: Sheet6_Physical_Design.md, 05_Synthesis_Verification_and_DFT.md
#===============================================================================

set design  "transceiver_top"
set RUN_TAG [expr {[info exists ::env(RUN_TAG)] ? $::env(RUN_TAG) : "baseline"}]
set PNR_TAG [expr {[info exists ::env(PNR_TAG)] ? $::env(PNR_TAG) : "util70"}]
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

report_timing -delay_type max -max_paths 10 -significant_digits 4 > ${rpt_dir}/timing_setup.rpt
report_timing -delay_type min -max_paths 10 -significant_digits 4 > ${rpt_dir}/timing_hold.rpt
report_constraint -all_violators                                  > ${rpt_dir}/violators.rpt
report_global_timing                                              > ${rpt_dir}/global_timing.rpt
report_power                                                      > ${rpt_dir}/power.rpt

puts "=== POST-LAYOUT STA COMPLETE: pnr=${PNR_TAG}, corner=${CORNER} ==="
quit
