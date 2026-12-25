set LIB "/work/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
set NETLIST "/work/repositories/rtl-learning/alu32/synthesis/alu32_sky130_tt_clean.v"

read_liberty $LIB
read_verilog $NETLIST
link_design alu32

read_sdc alu32.sdc

puts "\n========== DESIGN CHECK =========="
check_setup -verbose

puts "\n========== WORST MAXIMUM DELAY PATHS =========="
report_checks -path_delay max -format full_clock_expanded -group_path_count 10

puts "\n========== WORST SLACK =========="
report_worst_slack -max

puts "\n========== TOTAL NEGATIVE SLACK =========="
report_tns
