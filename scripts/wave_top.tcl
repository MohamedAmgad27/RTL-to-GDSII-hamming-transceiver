# wave_top.tcl : clean waveform setup for tb_transceiver_top
# Usage (Vivado Tcl console, simulation already open):
#     source <full path>/wave_top.tcl
restart
catch {remove_wave [get_waves *]}      ;# clear the old cluttered signal list

set tb /tb_transceiver_top

# Dividers: Vivado uses add_wave_divider (add_wave has no -divider option).
# Wrapped in catch so a missing divider command never aborts the script.
proc div {name} { catch {add_wave_divider $name} }

div "Clock / reset"
add_wave "$tb/clk" "$tb/rst_n"

div "TX"
add_wave "$tb/tx_start"
add_wave -radix hex "$tb/tx_data"
add_wave "$tb/tx_busy"
add_wave -radix hex "$tb/tx_link_out"

div "Error injection (testbench)"
add_wave -radix hex "$tb/err_mask"

div "RX"
add_wave -radix hex "$tb/rx_link_in"
add_wave "$tb/rx_valid" "$tb/rx_error"
add_wave -radix hex "$tb/rx_data"

div "FSM states  (TX: 0=IDLE 1=HDR 2=PAYLOAD | RX: 0=IDLE 1=PAYLOAD 2=SKIP)"
add_wave -radix unsigned "$tb/dut/u_tx/state" "$tb/dut/u_rx/state"

div "Scoreboard"
add_wave -radix unsigned "$tb/errors" "$tb/checks"

run all
