#===============================================================================
# File    : syn/cons/cons.tcl
# Purpose : Timing, area, and operating constraints for transceiver_top
#           Course reference: 04_Synthesis.md (pp. 54-71, 84)
#===============================================================================

if {![info exists CLK_PERIOD]}      { set CLK_PERIOD      4.0  }
if {![info exists CLK_UNCERTAINTY]} { set CLK_UNCERTAINTY 0.25 }
if {![info exists IO_DELAY_RATIO]}  { set IO_DELAY_RATIO  0.20 }

set HALF_PERIOD [expr {$CLK_PERIOD / 2.0}]
set IO_DELAY    [expr {$CLK_PERIOD * $IO_DELAY_RATIO}]

# Primary clock on port clk
create_clock -name clk -period $CLK_PERIOD -waveform [list 0 $HALF_PERIOD] [get_ports clk]

# Pre-CTS clock uncertainty: setup includes jitter + skew; hold is same-edge (skew only)
set_clock_uncertainty -setup $CLK_UNCERTAINTY [get_clocks clk]
set_clock_uncertainty -hold  0.05             [get_clocks clk]
set_clock_transition  0.10                    [get_clocks clk]

# Input delays on all inputs EXCEPT clk
set all_in_no_clk [remove_from_collection [all_inputs] [get_ports clk]]
set_input_delay -max $IO_DELAY -clock [get_clocks clk] $all_in_no_clk
set_input_delay -min [expr {$IO_DELAY * 0.25}] -clock [get_clocks clk] $all_in_no_clk

# Output delays on all outputs
set_output_delay -max $IO_DELAY -clock [get_clocks clk] [all_outputs]
set_output_delay -min 0.0       -clock [get_clocks clk] [all_outputs]

# Asynchronous active-low reset: exclude from synchronous data-path setup checks
set_false_path -from [get_ports rst_n]

# Drive strength and capacitive load modeling (Nangate 45nm cells)
set_driving_cell -lib_cell BUF_X4 -pin Z $all_in_no_clk
set_load [expr {4 * [load_of [get_lib_pins */INV_X1/A]]}] [all_outputs]

# Area optimization target
set_max_area 0

# Design rule constraints
set_max_fanout 16 [current_design]
