# 32-bit ALU: RTL-to-GDSII Implementation

## 1. Project Overview

This project implements and evaluates a 32-bit Arithmetic Logic Unit (ALU), progressing from RTL design and functional verification through synthesis, static timing analysis and physical implementation.

The physical implementation targets the SkyWater SKY130 HD standard-cell platform using OpenROAD Flow Scripts (ORFS).

The objective is to demonstrate an end-to-end digital ASIC implementation workflow and generate a final merged GDSII layout.

## 2. RTL Architecture

The original implementation is:

`repositories/rtl-learning/alu32/rtl/alu32.v`

This original ripple-based ALU was selected for the physical implementation.

Other architectures were investigated separately, including:

- Carry-lookahead ALU.
- Block-adder ALU.
- Direct and local CLA variants.
- Independent ADD/SUB implementation.

These alternatives were evaluated through synthesis and timing experiments. They were not all independently taken through the same complete physical-design flow.

## 3. Functional Verification

Recorded verification results:

| Verification | Result |
|---|---:|
| Directed tests | 20 passed |
| ADD/SUB arithmetic checks | 1,000 passed |
| Independent arithmetic reference checks | 1,000 passed |
| Logic and shift checks | 6,000 passed |
| Mapped-netlist equivalence comparisons | 10,080 passed |

These results document the functional checks performed on the ALU and mapped implementation.

## 4. Synthesis Comparison

| Architecture | Cell area (Liberty units) | Worst pre-layout arrival |
|---|---:|---:|
| Ripple baseline | 5839.3504 | 11.32 ns |
| Original CLA | 5497.7728 | 13.77 ns |
| Block-adder | 5396.4256 | 14.19 ns |
| Independent ADD/SUB | 5813.0752 | 11.55 ns |

These are synthesis and pre-layout timing results. They should not be confused with the post-route timing of the physical implementation.

## 5. Implementation Environment

- Host: Intel x86_64 MacBook Air.
- Operating system: macOS 12.7.6.
- Docker: 27.0.3.
- ORFS image: `openroad/orfs:latest`.
- OpenROAD: 26Q4-4490-g51b519df38.
- Yosys: 0.68.
- Platform: SKY130 HD.

The exact Docker image digest and environment details are recorded in `toolchain_versions.txt`.

## 6. Physical Design Configuration

The physical implementation used:

- Design name: `alu32`.
- Platform: `sky130hd`.
- Core utilization: 30%.
- Placement density: 0.40.
- SDC: project ALU timing constraints.

The supplied SDC uses an illustrative virtual-clock model for a combinational ALU. Timing results are therefore specific to this constraint model.

## 7. Physical Design Flow

The ORFS flow completed the following stages:

1. RTL canonicalization and synthesis.
2. Floorplanning.
3. Tap-cell insertion.
4. Power distribution network generation.
5. Global placement.
6. Detailed placement.
7. Clock-tree synthesis.
8. Global routing.
9. Detailed routing.
10. Metal fill.
11. GDS merging.
12. Final logic-equivalence checking.
13. Final reporting.

## 8. Physical Implementation Results

The final output directory is:

`physical/orfs/results/sky130hd/alu32/base/`

Important outputs:

| File | Description |
|---|---|
| `6_final.gds` | Final merged GDSII |
| `6_final.def` | Final physical design |
| `6_final.odb` | OpenDB database |
| `6_final.spef` | Extracted parasitics |
| `6_final.v` | Final implementation netlist |
| `6_final_lec.v` | Netlist used for final equivalence checking |

The final merged GDSII is approximately 2.4 MB.

The GDS merge log reported matching GDS/OAS cells for the LEF cells and no orphan cells in the final layout.

## 9. Timing and Routing Results

The final timing report (`6_finish.rpt`) recorded:

| Metric | Result |
|---|---:|
| Worst slack | +3.20 ns |
| TNS | 0.00 ns |
| Setup violations | 0 |
| Hold violations | 0 |
| Maximum slew violations | 0 |
| Maximum fanout violations | 0 |
| Maximum capacitance violations | 0 |

The global-routing report recorded +3.12 ns worst slack. The CTS report recorded +3.23 ns.

The detailed-routing log initially reported one metal-spacing violation during routing iterations. The final detailed-routing completion reported zero violations, with zero antenna, net and pin violations.

These results describe the completed ORFS run under its configured constraints. They do not independently establish foundry signoff DRC or LVS.

## 10. Limitations

1. Timing results depend on the supplied illustrative SDC constraints.
2. Results are specific to the selected library and timing corner.
3. Completion of the ORFS flow is not equivalent to foundry signoff.
4. No fabricated-chip measurements or silicon validation are claimed.
5. Alternative ALU architectures have synthesis comparisons, not equivalent full physical implementations.

## 11. Supporting Physical Design Evidence

See [Physical Design Evidence](physical_design_evidence.md) for placement, routing, overall layout and IR-drop visualizations, along with toolchain information.

## 12. Conclusion

The original 32-bit ALU RTL was taken through synthesis, floorplanning, placement, clock-tree synthesis, routing, metal fill and final GDSII generation using the SKY130 HD platform.

The ORFS flow completed, the final detailed-routing log reported zero violations, and the final timing report recorded +3.20 ns worst slack under the supplied SDC constraints.

The generated GDSII, implementation netlist, physical database, parasitic data, reports and logs provide an inspectable record of the implementation.

This project demonstrates a practical RTL-to-GDSII digital ASIC workflow, while distinguishing implementation-flow completion from foundry signoff and fabricated-silicon validation.
