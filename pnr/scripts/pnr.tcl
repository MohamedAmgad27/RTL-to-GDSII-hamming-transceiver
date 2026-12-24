#===============================================================================
# File    : pnr/scripts/pnr.tcl
# Purpose : Full Physical Design (PnR) flow in Synopsys IC Compiler I (Milkyway)
#           Course reference: 06_Physical_Design.md (pp. 99-107)
#
# Environment overrides (optional):
#   RUN_TAG     (default: baseline — selects syn/output/${RUN_TAG}/transceiver_top.v)
#   CORE_UTIL   (default: 0.70 — sweep to maximize utilization & minimize area)
#   PNR_TAG     (default: util70)
#===============================================================================

set design    "transceiver_top"
set RUN_TAG   [expr {[info exists ::env(RUN_TAG)]   ? $::env(RUN_TAG)   : "baseline"}]
set CORE_UTIL [expr {[info exists ::env(CORE_UTIL)] ? $::env(CORE_UTIL) : 0.70}]
set PNR_TAG   [expr {[info exists ::env(PNR_TAG)]   ? $::env(PNR_TAG)   : "util70"}]

set sc_dir   "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set nldm_dir "${sc_dir}/lib/Front_End/Liberty/NLDM"

set out_dir  "pnr/output/${PNR_TAG}"
set rpt_dir  "pnr/report/${PNR_TAG}"
set mw_lib   "pnr/mw_${PNR_TAG}"
file mkdir $out_dir $rpt_dir
if {[file exists $mw_lib]} { file delete -force $mw_lib }

set_app_var search_path    [list . $nldm_dir]
set_app_var link_library   [list * NangateOpenCellLibrary_ss0p95vn40c.db]
set_app_var target_library [list NangateOpenCellLibrary_ss0p95vn40c.db]

# 1. Create Milkyway Library & Load TLU+ Parasitics
create_mw_lib $mw_lib \
    -technology          ${sc_dir}/tech/techfile/milkyway/FreePDK45_10m.tf \
    -mw_reference_library ${sc_dir}/lib/Back_End/mdb \
    -open

set_tlu_plus_files \
    -max_tluplus  ${sc_dir}/tech/rcxt/FreePDK45_10m_Cmax.tlup \
    -min_tluplus  ${sc_dir}/tech/rcxt/FreePDK45_10m_Cmin.tlup \
    -tech2itf_map ${sc_dir}/tech/rcxt/FreePDK45_10m.map

# 2. Import Synthesized Netlist & SDC
import_designs syn/output/${RUN_TAG}/${design}.v -format verilog -top $design -cel $design
read_sdc       syn/output/${RUN_TAG}/${design}.sdc
set_propagated_clock [get_clocks clk]
save_mw_cel -as ${design}_1_imported

# 3. Floorplanning
create_floorplan -core_utilization $CORE_UTIL \
    -start_first_row -flip_first_row \
    -left_io2core 8.0 -bottom_io2core 8.0 -right_io2core 8.0 -top_io2core 8.0
save_mw_cel -as ${design}_2_fp

# 4. Power Planning (Rings + Standard-Cell Rails + Tap Cells)
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS

create_rectangular_rings \
    -nets {VDD VSS} \
    -left_offset 1.0 -left_segment_layer metal8 -left_segment_width 1.5 \
    -right_offset 1.0 -right_segment_layer metal8 -right_segment_width 1.5 \
    -bottom_offset 1.0 -bottom_segment_layer metal7 -bottom_segment_width 1.5 \
    -top_offset 1.0 -top_segment_layer metal7 -top_segment_width 1.5 \
    -extend_ll -extend_lh -extend_rl -extend_rh -extend_bl -extend_bh -extend_tl -extend_th

set_preroute_drc_strategy -max_layer metal6
preroute_standard_cells -fill_empty_rows -remove_floating_pieces
add_tap_cell_array -master TAP -distance 30 -pattern stagger_every_other_row
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_3_power

# 5. Placement & Pre-CTS Optimization
check_physical_design -stage pre_place_opt > ${rpt_dir}/check_pre_place.rpt
place_opt
psynopt
check_legality > ${rpt_dir}/legality_placed.rpt
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_4_placed

# 6. Clock Tree Synthesis (CTS)
set_driving_cell -lib_cell BUF_X16 -pin Z [get_ports clk]
set_clock_tree_options -clock_trees clk \
    -target_early_delay 0.1 -target_skew 0.2 \
    -max_capacitance 300 -max_fanout 10 -max_transition 0.3
set_clock_tree_options -clock_trees clk \
    -buffer_relocation true -buffer_sizing true -gate_relocation true -gate_sizing true
set_clock_tree_references -references [get_lib_cells */CLKBUF*]
define_routing_rule clk_route_rule \
    -widths   {metal3 0.14 metal4 0.28 metal5 0.28} \
    -spacings {metal3 0.14 metal4 0.28 metal5 0.28}
set_clock_tree_options -clock_trees clk \
    -routing_rule clk_route_rule -layer_list "metal3 metal4 metal5"
set_clock_tree_options -use_default_routing_for_sinks 1

clock_opt -only_cts -no_clock_route
report_clock_tree -summary          > ${rpt_dir}/cts_summary.rpt
report_clock_timing -type summary   > ${rpt_dir}/cts_timing.rpt
clock_opt -only_psyn -no_clock_route
route_group -all_clock_nets
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_5_cts

# 7. Routing, Hold Fixing & Optimization
set_delay_calculation_options -arnoldi_effort low
set_route_options -groute_timing_driven true -groute_incremental true \
    -track_assign_timing_driven true -same_net_notch check_and_fix
set_si_options -route_xtalk_prevention true -delta_delay true \
    -min_delta_delay true -static_noise true -timing_window true
set_fix_hold [all_clocks]
set_prefer -min [get_lib_cells "*/BUF_X2 */BUF_X1"]
set_fix_hold_options -preferred_buffer

route_opt
psynopt -only_hold_time -congestion
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS

# Report physical utilization BEFORE filler insertion (true std-cell utilization)
report_design -physical > ${rpt_dir}/pnr_physical_prefill.rpt
save_mw_cel -as ${design}_6_routed

# 8. Filler Cells, Redundant Vias & Signoff Checks (DRC / LVS)
insert_stdcell_filler \
    -cell_without_metal {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1} \
    -connect_to_power VDD -connect_to_ground VSS
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS

route_zrt_eco -open_net_driven true
insert_zrt_redundant_vias
verify_zrt_route > ${rpt_dir}/drc.rpt
route_zrt_detail -incremental true -initial_drc_from_input true
verify_zrt_route > ${rpt_dir}/drc_final.rpt

verify_lvs -ignore_floating_port -ignore_floating_net \
    -check_open_locator -check_short_locator > ${rpt_dir}/lvs.rpt
verify_pg_nets          > ${rpt_dir}/pg_nets.rpt
check_legality -verbose > ${rpt_dir}/legality_final.rpt

# 9. Final Reports
report_timing -delay_type max -max_paths 10 -significant_digits 4 > ${rpt_dir}/pnr_timing_setup.rpt
report_timing -delay_type min -max_paths 10 -significant_digits 4 > ${rpt_dir}/pnr_timing_hold.rpt
report_qor                                                        > ${rpt_dir}/pnr_qor.rpt
report_area -hierarchy                                            > ${rpt_dir}/pnr_area.rpt
report_power -hierarchy                                           > ${rpt_dir}/pnr_power.rpt
report_design -physical                                           > ${rpt_dir}/pnr_physical_postfill.rpt
report_congestion                                                 > ${rpt_dir}/pnr_congestion.rpt

save_mw_cel -as ${design}_7_signoff_final

# 10. Export GDSII, Netlists, SDF, and RC-Extracted SPEF
set_write_stream_options \
    -map_layer ${sc_dir}/tech/strmout/FreePDK45_10m_gdsout.map \
    -output_filling fill -child_depth 20 -output_outdated_fill \
    -output_pin {text geometry}
write_stream -lib $mw_lib -format gds -cells ${design}_7_signoff_final ${out_dir}/${design}.gds

define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri   true
set verilogout_equation false

write_verilog -pg -no_physical_only_cells ${out_dir}/${design}_icc.v
write_verilog     -no_physical_only_cells ${out_dir}/${design}_icc_nopg.v
write_sdf -version 2.1                    ${out_dir}/${design}_post.sdf

extract_rc
write_parasitics -format SPEF -output ${out_dir}/${design}.spef

close_mw_cel
close_mw_lib
puts "=== PNR COMPLETE: tag=${PNR_TAG}, util=${CORE_UTIL} ==="
quit
