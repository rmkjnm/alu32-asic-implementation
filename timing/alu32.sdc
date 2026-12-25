# Initial illustrative timing constraints
create_clock -name virtual_clk -period 10.0

# External input and output timing budgets
set_input_delay  -clock virtual_clk -max 0.5 [all_inputs]
set_output_delay -clock virtual_clk -max 0.5 [all_outputs]

# Input slew and output capacitive load
set_input_transition 0.1 [all_inputs]
set_load 0.05 [all_outputs]
