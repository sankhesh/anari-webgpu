# Instructions for coding agents

anari-webgpu is an ANARI device (C++17, helium framework) that renders with
WebGPU compute passes, and falls back to a software renderer when there is no
GPU device. Applications reach it only through the ANARI API, by the library
name `"webgpu"`. [CONTRIBUTING.md](CONTRIBUTING.md) applies to you as it does
to any contributor; this file lists what agents most often get wrong.

## Build and test

Configure needs an installed ANARI SDK and a WebGPU implementation (a
[Dawn release package](https://github.com/google/dawn/releases) or
wgpu-native through `WGPU_NATIVE_DIR`). It fails when neither is found. CI
runs:

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DWEBGPU_BACKEND=dawn \
  "-DCMAKE_PREFIX_PATH=<anari-sdk-install>;<dawn-package>"
cmake --build build --config Release --parallel
ctest --test-dir build -C Release --output-on-failure
```

- `ANARI_WEBGPU_DISABLE=1` forces the software renderer. Each rendering test
  runs once with it and once on the GPU, as `<name>_gpu`.
- The `_gpu` tests, `test_slang_material` and `test_buffer_cache` need a GPU
  and report "skipped" without one. Say so when they were skipped; a skip is
  not a pass.
- After editing anything in `shaders/`, build the `anari_webgpu_update_wgsl`
  target and commit `generated/` with the shader.
  `test_generated_wgsl_up_to_date` fails otherwise.
- The web build is described under "Building for the web" in the README.
  `.github/workflows/pages.yml` is the reference for its options.

## Where things go

- Object types live in directories named after them (`camera/`, `geometry/`,
  `material/`, `volume/`, ...). `frame/Frame.cpp` runs the GPU passes and the
  software renderer.
- `WebGPUDefinitions.json` and `extensions/` define the subtypes, parameters
  and extensions the device reports. Add a parameter there, not only in C++.
- Shader interfaces, shading models and intersection code that another
  renderer could use belong in [SlangKit](https://github.com/sankhesh/SlangKit),
  which CMake fetches at the commit pinned in `CMakeLists.txt`. Do not copy
  SlangKit code into this repository.
- Code lives in the `anari_webgpu` namespace. A new object type uses
  `WEBGPU_ANARI_TYPEFOR_SPECIALIZATION` in its header and
  `WEBGPU_ANARI_TYPEFOR_DEFINITION` in exactly one source file.

## Rules

- `commitParameters()` only reads parameters. `finalize()` validates and
  builds derived state. Objects must survive missing and mistyped parameters.
- The device must work with no GPU. Guard every use of a WebGPU handle, and
  give a feature added to the GPU path a software equivalent or a warning
  that it is missing there.
- Structs shared between C++ and Slang match in size, alignment and field
  order. Matrices are column-major in C++ and transposed on upload.
- Report problems through `reportMessage`, not `printf` or `std::cerr`.
- A change in behavior comes with a test in `tests/`.
- A change an application could notice is listed in
  [COMPATIBILITY.md](COMPATIBILITY.md); record it in `CHANGELOG.md`.
- Format C++ with clang-format 18.1.8 (`pre-commit run --all-files`); CI
  checks it. Keep comments to a minimum and use US English.
- Workflows pin actions by commit, set `persist-credentials: false` and
  request the least `permissions` that work.

## Commits and pull requests

- Write the commit summary as one or two plain sentences, without prefixes.
- Do not add co-author, session or tool trailers to commits, or tool
  attribution to pull requests. The person who submits the change is its
  author.
- Say in the pull request how AI was used, and fill in the template's
  testing section with what was actually run.
- Reviews follow [REVIEW.md](REVIEW.md).
