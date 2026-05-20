# Code Package for the paper: Satellite-mapped damage observations reshape seismic risk maps and intervention priorities

## 1. Package Title And Manuscript Linkage

This archive contains the code and direct supporting inputs used for the manuscript submission, including the model demos, the main-text Figure 1 to Figure 4 reproduction scripts, and the Table 1 reproduction script.

## 2. Package Contents

- `model_demo/`
  - Core MATLAB model components
  - `demo_loss_fatality.m`
  - `demo_accessibility.m`
  - `data/` with direct example inputs and bundled precomputed runtime accelerators
- `main_text_reproduction/`
  - `run_all_figures.m` for the main-text figures
  - `figure_1/` to `figure_4/` with figure-specific code and direct supporting inputs
  - `table_1/` with the Table 1 source data and formatting script
- `run_package.m`
  - Single package entrypoint that runs the demos, main-text figure reproduction, and Table 1 reproduction

## 3. System Requirements

- MATLAB R2026a Update 1
- Windows (tested on Windows)
- Required MATLAB toolbox: Mapping Toolbox
- GPU support is optional; the demo scripts use a GPU only when one is available

## 4. Third-Party Dependencies

- Bundled `matlab_bgl` under `model_demo/utils/matlab_bgl/`
- No additional external non-MathWorks dependency is required to run the packaged workflows

## 5. Installation And Setup

1. Extract the archive to a local directory.
2. Open MATLAB.
3. Change the current working directory to the package root.

No external download is required beyond MATLAB and the toolbox listed above.
Typical package setup time on a current computer is about 2 to 5 minutes, excluding any separate MATLAB or toolbox installation.

## 6. Reproduction Instructions

Run the complete package from the package root:

```matlab
run('run_package.m')
```

Run the model demos only:

```matlab
addpath(fullfile(pwd, 'model_demo'))
demo_loss_fatality
demo_accessibility
```

Run the main-text figures only:

```matlab
run(fullfile(pwd, 'main_text_reproduction', 'run_all_figures.m'))
```

Run Table 1 only:

```matlab
addpath(fullfile(pwd, 'main_text_reproduction', 'table_1'))
run_table_1
```

## 7. Expected Outputs

- Demo outputs are written under `model_demo/outputs/`
- Figure outputs are written under each figure folder's local `outputs/` directory
- Main-text figure panel exports are written under:
  - `main_text_reproduction/figure_1/outputs/panels/`
  - `main_text_reproduction/figure_2/outputs/panels/`
  - `main_text_reproduction/figure_3/outputs/panels/`
  - `main_text_reproduction/figure_4/outputs/panels/`
- Table 1 outputs are written under `main_text_reproduction/table_1/outputs/`

## 8. Runtime Note

Approximate runtimes on the tested MATLAB environment are:

- `demo_loss_fatality`: less than 1 minute
- `demo_accessibility`: about 2 to 3 minutes
- Full main-text figure reproduction: about 2 minutes
- Full package run: about 4 to 5 minutes

Actual runtime depends on local hardware and MATLAB configuration.

## 9. Data Note

This archive contains:

- direct input data needed by the packaged examples and figure/table scripts
- bundled precomputed inputs used to shorten runtime for the demo workflows, including:
  - `BuildQuickSimData_*`
  - `RoadQuickSimData_*`
  - `BuildProb_*`
  - `RoadProb_*`
  - `TT_*`
  - `BuildingState_*`
  - `selstate_*`
- no hidden dependency on files outside the package root

The package does not include pre-generated figure or table outputs as part of the release artifact.

## 10. Code Availability Note

This archive is the manuscript submission package provided with the paper. No public code repository or DOI has been assigned at this stage.

## 11. License Note

No reuse license has been assigned to this submission package at this stage.

## 12. Contact Note

For questions about the package, please contact the corresponding author listed in the manuscript.
