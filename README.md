## Structure
- `include/cudacpp/`: Public headers (Your library's API). 
- `src/`: Library implementation (`.cpp` + `.cu`)
- `apps/`: Small executable entry points (demos, repros, tools). Meant for profilining/debugging because the let you run one focused workload without the test harness.
- `tests/`: Unit/integration tests. Split by lables:
  - CPU tests run anywhere (CI included)
  - GPU tests only run where a CUDA GPU exists
- `bench/`: Microbenchmarks (Google Benchmark). Keeps performance tracking separate from correctness tests.
- `cmake/`: Reusable CMake helpers (warnings, sanitizer toggles, etc.). Keeps `CMakeLists.txt` readable and consistent across targets.
- `scripts/`: One-command workflows: profile, sanitize, etc.
- `external/vcpkg/` + `vcpkg.json`: Dependency management. On configure, `vcpkg` can auto-install deps declared in `vcpkg.json`.
- `.github/workflows/`: CI pipelienes (compile + CPU tests on hosted runners; GPU tests on a GPU runner)

## Build Tools

### 1. CMake + Ninja + Presets
   - CMake Presets: standardize build dirs + options. Configure presets for different sets of flags.
   - Ninja: fast incremental builds.

### 2. CUDA Architectures
   - `dev` preset: `native` => compiles for the GPU(s) on the machine configuring the builds.
   - `release` preset: `all-major` => compile for all major real architectures

### 3. `vcpkg` for Dependency Management
   - Using manifest mode `vcpkg` detects `vcpkg.json` and runs `vcpkg install` automatically

### Usage

- #### Adding new dependencies
Add dependencies only via `vcpkg.json`.
To reconfigure run:<br/>
```bash
cmake --preset dev
```

- #### Development Iterations
Setup (once):
```bash
cmake --preset dev
```
Build:
```bash
cmake --build --preset dev -j
```
Run Tests:
```bash
cmake --test-dir build/dev -L cpu --output-on-failure
```

- Selective Building (when iterating):
```bash
cmake --build build/dev -t vector_add_app -j
```

## Scripts
- `scripts/sanitize_gpu.sh`: Runs <b>NVIDIA Compute Sanitizer</b> to catch correctness issues:
     - `memcheck`: OOB / misaligned / leaks
     - `racechecks`: shared-memory hazards
     - `initcheck`: uninitialized global reads
     - `synccheck`: bad sync usage
     ### Usage
    ```bash
    ./scripts/sanitize_gpu.sh ./build/dev/vector_add_app
    ```
- `scripts/profile_nsys.sh`: Runs <b>NVIDIA Nsight Systems</b> to profile the captured ranges using `cudaProfilerApi` and `nvtx`.
     ### Usage
     ```bash
     ./scripts/profile_nsys.sh report ./build/dev/vector_add_app
     ```
- `scripts/profile_ncu.sh`: Runs <b>NVIDIA Nsight Compute</b> to profile individual kernels.
     ### Usage
     ```bash
     ./scripts/profile_ncu.sh report ./build/dev/bench_vector_add --benchmark_filter=BM_VectorAdd
     ```

## Development Guide
- Recommended Iteration Loop:
    1. <b>Implement</b> (`src/` + `include/`)
    2. <b>Unit Test</b> (CPU tests always, GPU tests when applicable)
    3. <b>Sanitize</b>
    4. <b>Profile</b> (Nsight Systems => Nsight Compute)
    5. <b>Benchmark</b> (track regression with Google Benchmark)

