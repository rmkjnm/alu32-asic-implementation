set LIB "/work/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
set NETLIST "synthesis/alu32_cla_block_sky130.v"

read_liberty $LIB
read_verilog $NETLIST
link_design alu32
read_sdc timing/alu32.sdc

puts "\n===== DETAILED OPCODE-TO-ZERO PATH ====="
report_checks -from [get_ports opcode[2]] -to [get_ports zero] \
    -path_delay max -format full_clock_expanded \
    -fields {slew cap input_pin net fanout} -digits 4
