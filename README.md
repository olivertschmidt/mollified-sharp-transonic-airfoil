# [JCP reviewer preview] Mollified–Sharp Decomposition for Transonic Airfoil Flows

MATLAB implementation of the mollified–sharp decomposition and parametric
POD–GPR model for shock-bearing transonic RAE2822 flows. The code trains the
reduced-order model, predicts pressure fields at unseen operating conditions,
evaluates pressure and surface-pressure coefficient errors, and generates the figures and
summary quantities reported in:

> Oliver T. Schmidt, “Mollified–sharp decomposition: a probabilistic
> regularization of parametric POD for shock-bearing flows.”

## Acknowledgment

This modular implementation was refactored from the author’s original
research scripts with assistance from OpenAI Codex.

## Requirements

- MATLAB R2026a
- Statistics and Machine Learning Toolbox
- Approximately 12 GB of free disk space for first-time data preparation
- Python with NumPy and SciPy only when converting the source NumPy archive

Image Processing Toolbox accelerates connected-component and nearest-point
operations; the implementation includes MATLAB fallbacks when it is absent.

The MATLAB tests do not require the RAE2822 database or network access.

## Quick start

The repository root contains three runnable entry points:

- `run_example` tries the complete method with reduced settings.
- `reproduce_publication` rebuilds the reported full-resolution results.
- `run_tests` runs the offline verification suite.

Clone the repository and run the reduced example:

```matlab
run_example
```

The example uses a \(45\times45\) Cartesian grid, 60 training cases, and 12
testing cases. These reduced settings verify the complete workflow but are
not the settings used for the publication results.

For programmatic use:

```matlab
addpath(genpath("src"))
options = reducedRAE2822Options();
options.paths.data_root = "/path/to/RAE2822";
[model, results, artifacts] = trainRAE2822Model(options);
```

The returned values contain the trained reduced-order model, prediction-error
results, and reusable preprocessing quantities.

## RAE2822 data

The authoritative data source is Giovanni Catalani’s Zenodo record:

<https://zenodo.org/records/12700680>

Associated article:

<https://doi.org/10.1016/j.compfluid.2022.105759>

The preparation workflow uses:

```text
Archive: https://zenodo.org/records/12700680/files/data.zip?download=1
Expected size: approximately 2.6 GB
MD5: 3a95e039053e7cb4d49776b8f3ab012c
Data license: CC BY 4.0
```

If prepared MAT files are unavailable, the supported entry points can
download, verify, safely extract, and convert the archive. Downloads are
staged under a partial filename and accepted only after MD5 verification.
Prepared files are reused on subsequent runs.

The data location is resolved in this order:

1. `options.paths.data_root`
2. the `SMPOD_DATA_ROOT` environment variable
3. the project-local `data/RAE2822` directory

Set

```matlab
options.data.auto_download = false;
```

to disable network access.

The converter requires NumPy and SciPy. An isolated environment can be
created with:

```bash
python3 -m venv .venv
.venv/bin/pip install -r tools/requirements-data.txt
```

Then select that interpreter:

```matlab
options.data.python_executable = ...
    fullfile(pwd, ".venv", "bin", "python");
```

The source arrays are preserved during conversion. The Catalani files use the
following physical velocity-component convention:

```text
physical u_x = source Vy
physical u_y = source Vx
```

This mapping is applied once at the data-ingestion boundary and validated
against the freestream angle and speed. Cartesian fields use
`[X,Y] = ndgrid(x,y)`, so array dimension 1 is \(x\) and dimension 2 is \(y\).

## Reproduce the publication results

Run:

```matlab
reproduce_publication
```

This uses the full 250 x 250 grid and all retained training and testing
conditions. It writes the numerical state to `output/publication_run.mat` and
the generated PNG and FIG files to `output/publication_figures/`.

The primary reference values are:

| Quantity | Value |
|---|---:|
| Mean training relative-\(L^2\) pressure error | 0.0288142 |
| Mean training surface-\(C_p\) error | 0.0152406 |
| Mean testing relative-\(L^2\) pressure error | 0.0526190 |
| Mean testing surface-\(C_p\) error | 0.0234297 |
| Mollified-field POD rank | 28 |
| Total sharp-correction POD rank | 271 |
| Total regressions | 327 |
| Sector-presence counts | [284, 128, 33, 23] |
| Shock-free training cases | 48 |

The standard POD–GPR comparison uses 59 modes. A full MATLAB R2026a run
produced mean errors `[0.0398721, 0.0210727, 0.0765887, 0.0341846]` for
training pressure, training surface \(C_p\), testing pressure, and testing
surface \(C_p\), respectively. These are reported separately because
optimized `fitrgp` results are not bitwise portable across MATLAB releases.

To regenerate figures from a compatible saved run without retraining, set
`reuse_saved_run = true` in `reproduce_publication.m`.

## Tests

Run the offline MATLAB suite:

```matlab
run_tests
```

Run the offline converter fixture:

```bash
python3 tools/test_prepare_rae2822_data.py
```

The MATLAB tests cover Cartesian derivative orientation, the directional
shock indicator, the RAE2822 velocity and field contracts, path resolution,
verified-download behavior, cache compatibility, the exact
mollified–sharp identity, alignment transformations, and publication-summary
accounting.

## Repository layout

```text
run_example.m          Reduced user example
reproduce_publication.m  Full publication reproduction
run_tests.m            Offline MATLAB test suite
src/                   Model, configuration, and numerical implementation
visualization/         Result and diagnostic visualization
publication/           Publication figure generators
tests/                 Offline and reduced integration tests
tools/                 RAE2822 NumPy-to-MAT conversion
```

Generated data, caches, downloaded archives, converted datasets, figures, and
Python environments are excluded from version control.

## Citation

Use the metadata in `CITATION.cff` when citing this software. The associated
article DOI will be added when available.

## License

The software is distributed under the BSD 3-Clause License. The RAE2822 data
remain subject to the CC BY 4.0 license stated in the source Zenodo record.
