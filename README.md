# 32-bit ALU: RTL to GDSII using SKY130

This repository contains my implementation of a 32-bit Arithmetic Logic Unit (ALU), starting from Verilog RTL and taking it through synthesis and physical design to generate a GDSII layout.

I worked on this project to understand how a digital circuit moves from an RTL description to an actual physical layout. Along the way, I experimented with different adder architectures, checked their functionality, compared synthesis results, and completed the physical-design flow using the SKY130 HD platform.

This is an academic and learning project. The generated GDSII is the result of an open-source RTL-to-GDSII flow; it is not a fabricated chip or a claim of foundry signoff.

## What is included

- Verilog RTL for the 32-bit ALU and the different architecture experiments.
- Testbenches for functional and arithmetic verification.
- Synthesis outputs and logs.
- Timing constraints and static timing analysis scripts.
- OpenROAD-flow-scripts configuration for SKY130 HD.
- Final physical-design outputs, including GDSII, DEF, ODB, SPEF and Verilog.
- Physical-design reports, logs and layout visualisations.

## Design and experiments

I started with a ripple-based ALU implementation and then explored alternative adder implementations, including carry-lookahead and block-based approaches.

The different versions were checked against reference behaviour. I also compared their synthesis area and timing results to understand how changing the arithmetic architecture affected the mapped circuit.

### Synthesis comparison

| Architecture | Area (Liberty units) | Worst pre-layout arrival |
|---|---:|---:|
| Ripple baseline | 5839.3504 | 11.32 ns |
| Original CLA | 5497.7728 | 13.77 ns |
| Block adder | 5396.4256 | 14.19 ns |
| Independent ADD/SUB | 5813.0752 | 11.55 ns |

These are synthesis and pre-layout timing results. They should not be confused with the final routed timing results.

The ripple-based implementation was selected for the completed physical-design run.

## Functional verification

The project includes directed tests, random arithmetic checks, logic and shift checks, and mapped-netlist equivalence checks.

The recorded verification results include:

- 20 directed tests passed.
- 1,000 arithmetic checks passed.
- 1,000 independent arithmetic reference checks passed.
- 6,000 logic and shift checks passed.
- 10,080 mapped-netlist equivalence comparisons passed.

## Physical design

The selected RTL was taken through the OpenROAD-flow-scripts flow using the SKY130 HD platform.

The completed flow included:

1. RTL synthesis
2. Floorplanning
3. Tap-cell and power-grid insertion
4. Global and detailed placement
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

These results are under the timing constraints used in this project. The SDC uses an illustrative virtual clock and should not be treated as a production interface timing specification.

## Physical layout

The following images are generated from the completed physical-design run.

### Combined physical-design view

![Combined physical design](documentation/assets/final_all.webp)

### Placement

![Placement view](documentation/assets/final_placement.webp)

### Routing

![Routing view](documentation/assets/final_routing.webp)

### IR drop

![IR drop view](documentation/assets/final_ir_drop.webp)

## Tools used

- Verilog
- Yosys
- OpenROAD
- OpenROAD-flow-scripts
- SKY130 HD platform
- Static timing analysis
- Docker

The tool versions and additional project details are available in the `documentation` directory.

## Running the physical-design flow

The physical-design configuration is in:

`physical/orfs/config/config.mk`

The original flow was run using OpenROAD-flow-scripts in a Docker container with the SKY130 HD platform. The configuration and constraints are included here for reference.

The final physical-design outputs are provided in `physical/orfs/results/`. They are included so that the implementation can be inspected without having to run the entire flow again.

## Limitations and next steps

This project helped me understand the connection between RTL design, synthesis, timing analysis and physical implementation.

There are still important steps beyond this work. In particular, the timing constraints are illustrative, and the results have not been through independent foundry signoff. A complete manufacturing flow would require the appropriate signoff checks, process-specific requirements and foundry submission process.

My aim with this repository is to document what I built, preserve the results, and make the work available for others who are learning digital design and physical implementation.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
