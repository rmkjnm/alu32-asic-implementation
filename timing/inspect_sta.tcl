set LIB "/work/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
set NETLIST "../synthesis/alu32_sky130_tt_clean.v"

read_liberty $LIB
read_verilog $NETLIST
link_design alu32
read_sdc alu32.sdc

puts "\n===== TOP 5 CRITICAL PATHS ====="
report_checks -path_delay max -group_path_count 5

puts "\n===== INPUT PORT ARRIVALS ====="
report_checks -from [all_inputs] -to [all_outputs] \
    -path_delay max -group_path_count 10

puts "\n===== OUTPUT PORT REQUIRED TIMES ====="
report_checks -to [all_outputs] \
    -path_delay max -group_path_count 10
