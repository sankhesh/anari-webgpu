---
applyTo: "**"
excludeAgent: "cloud-agent"
---

# Reviewing anari-webgpu

anari-webgpu is an ANARI device (C++17, helium framework) that renders with
WebGPU compute passes and falls back to a software renderer when there is no
GPU device. Applications reach it only through the ANARI API.

## How to review

- Work out why the change is needed and what an application should see before
  and after. Read the callers and the code around the diff.
- Judge the design before the details: is the problem solved at the right
  layer, and does behavior outside the change stay the same?
- Trace the most consequential change from an ANARI call to its result, and
  look for an input or an order of commits that breaks it.
- Report only substantive problems. A sound change can have no comments.
- For each problem, give the trigger, what should happen, what happens
  instead, and the smallest fix.
- Do not present an unanswered question or an unmeasured speedup as a defect.
  Ask the question.
- Suggest an alternative only with its concrete benefit and cost. Do not ask
  for rewrites on taste.
- Comment once on a repeated pattern and name the other places.
- Prefix trivial remarks with `nit:`. Do not comment on formatting.
- Do not flag problems the change did not introduce, unless it makes them
  worse or depends on them.

## Compatibility

- A new or changed parameter, subtype, extension, property or frame channel
  must appear in `WebGPUDefinitions.json` or `extensions/`, in `README.md`,
  and in `CHANGELOG.md`. Flag a parameter that is only read in C++.
- Removing or renaming any of those breaks applications. Flag it unless the
  pull request says so and `CHANGELOG.md` records it.
- A change to the SlangKit `GIT_TAG` in `CMakeLists.txt` must say whether a
  `k*InterfaceVersion` constant changed.

## Correctness

- `commitParameters()` only reads parameters; `finalize()` validates and
  builds derived state. Objects must survive missing, mistyped and unset
  parameters.
- Every read of an application array is bounded by the array's size. Index
  values are checked against the vertex count.
- A cached GPU buffer is rebuilt only when its `CacheKey` changes. Flag a
  buffer built from an object or array whose stamp is not in the key.
- A change to the compute passes in `frame/Frame.cpp` or `shaders/` needs the
  matching change in the software renderer (`softwareRasterize`,
  `softwareRaymarchVolume`), or a warning that the feature is missing there.
- A struct shared between C++ and Slang must match in size, alignment and
  field order. Matrices are column-major in C++ and transposed on upload.
- The device must work with no GPU: flag a use of a WebGPU handle that is not
  guarded by a check for the software path.
- Every WebGPU object that is created is released on every path.
- A compute stage binds at most 8 storage buffers; `raster` and `pbr` already
  use 8.
- Values written next to the depth buffer in a compute pass must belong to
  the fragment that won the atomic depth test.
- Frame state read by `map`, `getProperty` or `frameReady` must wait for the
  render task.

## Shaders

- A change under `shaders/` must come with the regenerated files in
  `generated/`.
- Derivatives and implicit-level texture sampling must be in uniform control
  flow.
- Shader code that another renderer could use belongs in SlangKit, not here.

## Tests and workflows

- A change in behavior comes with a test in `tests/`. Check what the test
  asserts, not only that it exists.
- Workflow changes pin actions by commit, set `persist-credentials: false`
  and request the least `permissions` that work. A new download has a pinned
  version and a hash.

## Style

- Comments are kept to a minimum. Flag comments that restate the code.
- US English spelling.
