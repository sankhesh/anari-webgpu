# Review guide

What to check when reviewing a change to anari-webgpu.
[CONTRIBUTING.md](CONTRIBUTING.md) has the build and test instructions; this
page lists what a review should catch. Automated reviewers get the same
points from `.github/instructions/review.instructions.md`; keep the two in
step.

## How to review

- Establish why the change is needed and what an application should see
  before and after. Read the callers and the code around the diff; the diff
  alone does not show the contract.
- Judge the design first: does it solve the problem at the right layer, and
  does behavior outside the change stay the same? Then read the
  implementation.
- Trace the most consequential change from an ANARI call to a pixel or a
  property, and look for an input or a sequence of commits that breaks it.
- Say what blocks the change and what would resolve it. Mark optional
  suggestions as optional, and prefix trivial ones with `nit:`.
- Comment once on a repeated pattern and name the other places.
- Say what you ran and what you could not run. Passing tests do not prove
  the behavior; read what they assert.
- A sound change can have no findings.

## Scope

- Applications reach the device only through the ANARI API. Flag anything
  that asks an application to include a header from this repository or link
  against the device.
- Shader interfaces, shading models and intersection code that another
  renderer could use belong in SlangKit. Flag copies of SlangKit code.
- The device must keep working with no GPU. Flag a code path that
  dereferences a WebGPU handle without checking for the software path.

## Compatibility

- A new or changed parameter, subtype, extension, property or frame channel
  must appear in `WebGPUDefinitions.json` or `extensions/`, in the README,
  and in `CHANGELOG.md`.
- Removing or renaming any of them is a breaking change. See
  [COMPATIBILITY.md](COMPATIBILITY.md).
- A change to the pinned SlangKit commit needs a note on whether a
  `k*InterfaceVersion` moved, because shading overrides are written against
  those interfaces.

## Correctness

- **Parameter lifecycle.** `commitParameters()` only reads parameters;
  `finalize()` validates and builds derived state. An object must be usable
  after any order of set, unset and commit, including missing and mistyped
  parameters.
- **Arrays.** Every read of an application array must be bounded by its
  declared size. Index arrays must be checked against the vertex count before
  they reach a shader or the software renderer.
- **Buffer caching.** A cached GPU buffer is reused while its `CacheKey` is
  unchanged. The key must include the commit stamp of every object and the
  data stamp of every array the buffer is built from. A buffer built from a
  new input without a new key entry shows stale data.
- **GPU and software agree.** A feature or fix in the compute passes needs
  the same change in the software renderer, or a warning. The reverse holds
  too.
- **Uniform layouts.** A struct shared between C++ and Slang must match in
  size, alignment and field order. Matrices are column-major in C++ and are
  transposed on upload.
- **WebGPU limits.** A compute stage may bind at most 8 storage buffers by
  default; `raster` and `pbr` are at that limit.
- **Races in compute passes.** Depth is resolved with an atomic minimum.
  Anything written next to it must be keyed on winning that depth.
- **WebGPU object lifetimes.** Every created buffer, bind group, pipeline and
  shader module needs a matching release, on every path.
- **Threads.** `renderFrame` runs on the device's task queue. Frame state
  read by `map`, `getProperty` or `frameReady` must wait for it.

## Shaders

- An edit under `shaders/` comes with the regenerated `generated/`.
- WGSL requires derivatives and implicit-level texture sampling in uniform
  control flow.
- `import core` resolves to Slang's built-in module.

## Build and workflows

- A new download needs a pinned version and a hash.
- Workflow changes pin actions by commit, set `persist-credentials: false`
  on checkout, and request the least `permissions` that work.

## Style

- Comments are kept to a minimum. Flag comments that restate the code.
- US English spelling.
- Every change in behavior comes with a test.
