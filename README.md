# 32-bit ALU: RTL to GDSII using SKY130

This is a project I worked on to understand how a digital circuit goes from Verilog RTL to a physical chip layout.

I designed and tested a 32-bit Arithmetic Logic Unit (ALU), experimented with different adder architectures, compared their synthesis results, and took one implementation through the RTL-to-GDSII flow using the SKY130 HD platform.

This repository contains the RTL, testbenches, synthesis results, timing analysis, physical-design reports and the final layout files.

## 1. Design

The ALU is a 32-bit design supporting arithmetic, logical and shift operations.

I started with a ripple-based implementation and also experimented with carry-lookahead and block-based adder architectures.

After comparing the implementations, I selected the ripple-based ALU for the complete physical-design flow.

## 2. Synthesis comparison

The following table shows the synthesis results from the different implementations.

| Architecture | Area (Liberty units) | Worst pre-layout arrival |
|---|---:|---:|
| Ripple baseline | 5839.3504 | 11.32 ns |
| Original CLA | 5497.7728 | 13.77 ns |
| Block adder | 5396.4256 | 14.19 ns |
| Independent ADD/SUB | 5813.0752 | 11.55 ns |

These are pre-layout results and are not the final routed timing measurements.

## 3. Functional verification

The recorded verification results include:

- 20 directed tests passed.
- 1,000 arithmetic checks passed.
- 1,000 independent arithmetic reference checks passed.
- 6,000 logic and shift checks passed.
- 10,080 mapped-netlist equivalence comparisons passed.

## 4. Physical design

I used OpenROAD-flow-scripts with the SKY130 HD platform to take the selected RTL through the physical-design flow.

The flow included:

1. Synthesis
2. Floorplanning
3. Tap-cell and power-grid insertion
4. Placement
5. Clock-tree synthesis
6. Global routing
7. Detailed routing
8. Fill and GDS merge
9. Final equivalence checking and reporting

### Final results

| Metric | Result |
|---|---:|
| Final worst setup slack | +3.20 ns |
| Total negative slack | 0.00 ns |
| Setup violations | 0 |
| Hold violations | 0 |
| Final detailed-routing violations | 0 |

These results apply to the timing constraints used in this project. The SDC uses an illustrative virtual clock, so these numbers should not be interpreted as production timing signoff.

## 5. Physical layout

The following images are from the completed physical-design run.

### Combined physical-design view

![Combined physical design](documentation/assets/final_all.webp)

### Placement

![Placement](documentation/assets/final_placement.webp)

### Routing

![Routing](documentation/assets/final_routing.webp)

### IR drop

![IR drop](documentation/assets/final_ir_drop.webp)

## 6. Repository structure

- `rtl/` - Verilog RTL implementations.
- `tb/` - Testbenches.
- `synthesis/` - Synthesis netlists and logs.
- `timing/` - Timing constraints, scripts and reports.
- `physical/orfs/config/` - OpenROAD-flow-scripts configuration.
- `physical/orfs/results/` - Final physical implementation files.
- `physical/orfs/reports/` - Physical-design reports and visualisations.
- `physical/orfs/logs/` - Flow logs.
- `documentation/` - Project report, evidence and tool versions.

## 7. Tools used

- Verilog
- Yosys
- OpenROAD
- OpenROAD-flow-scripts
- SKY130 HD platform
- Docker

Tool versions and additional details are documented in the `documentation/` directory.

## 8. Notes and limitations

This is a learning and academic project. The flow completed and generated a GDSII layout, but this does not mean that the design has been fabricated or has passed independent foundry signoff.

The timing constraints are illustrative. A production implementation would need realistic interface constraints and the appropriate signoff checks.

The final physical-design outputs are included in this repository so that the implementation can be inspected without rerunning the complete flow.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
