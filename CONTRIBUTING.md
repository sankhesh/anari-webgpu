# Contributing to anari-webgpu

anari-webgpu is an ANARI device, so applications reach it only through the
ANARI API. This guide covers how to build and test a change and what a pull
request needs before it is reviewed.

## What belongs here

- Rendering of ANARI objects with WebGPU, and the software renderer that
  takes over when no GPU device is available.
- The device's Slang shaders in `shaders/` and their precompiled WGSL in
  `generated/`.

Shader interfaces, shading models and intersection code that another
renderer could use belong in [SlangKit](https://github.com/sankhesh/SlangKit),
which this device shares with VTK's WebGPU backend. Changes to the ANARI API
or to helium belong in the
[ANARI SDK](https://github.com/KhronosGroup/ANARI-SDK).

For anything larger than a fix, open an issue first and describe the problem.

Everyone taking part follows the [code of conduct](CODE_OF_CONDUCT.md).

## Build and test

You need CMake 3.22 or newer, a C++17 compiler, Python 3 (the ANARI SDK's
code generator uses it), an installed ANARI SDK and a WebGPU implementation.
CI uses [Dawn's release packages](https://github.com/google/dawn/releases);
`.github/actions/dependencies/action.yml` names the ANARI SDK commit and the
Dawn release it tests with.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DWEBGPU_BACKEND=dawn \
  "-DCMAKE_PREFIX_PATH=<anari-sdk-install>;<dawn-package>"
cmake --build build
ctest --test-dir build --output-on-failure
```

CMake fetches the pinned SlangKit commit, which downloads its pinned Slang
release, unless `find_package(SlangKit)` finds an installed one.

## Tests

Add or update a test with every change in behavior.

- The rendering tests in `tests/` build a scene through the ANARI API and
  check pixels. Each runs twice: once with `ANARI_WEBGPU_DISABLE=1`, on the
  software renderer, and once as `<name>_gpu`, on the GPU renderer.
- The `_gpu` tests, `test_slang_material` and `test_buffer_cache` need a GPU
  device and report "skipped" without one. Run them on a machine with a GPU
  when a change touches the compute passes, buffer uploads or shading
  overrides.
- The tests check with `assert`, so `tests/CMakeLists.txt` keeps `assert`
  enabled in every build type. Call `skipWithoutGpu()` from `TestGpu.h`
  after creating the device in a new rendering test.
- `test_shaders` compiles every program with its overrides and hooks.
- `test_generated_wgsl_up_to_date` fails while `generated/` differs from what
  the shaders compile to. After editing a shader, build the
  `anari_webgpu_update_wgsl` target and commit `generated/` with the shader.
- The GPU and software renderers are expected to produce the same image for
  the same scene. A feature added to one needs the other, or a warning that
  says it is missing.

The [ANARI conformance test suite](https://github.com/KhronosGroup/ANARI-SDK/tree/next_release/cts)
is not part of CI. Say in the pull request if you ran it.
[CONFORMANCE.md](CONFORMANCE.md) has the latest results and how to
reproduce them.

## Code style

- C++ is formatted with VTK's `.clang-format`, using clang-format 18. Other
  versions format a few constructs differently, and CI checks with 18.1.8.
  [pre-commit.ci](https://pre-commit.ci) formats each pull request and pushes
  a commit with the changes to its branch. On a branch in a fork, that needs
  "Allow edits by maintainers", which is on by default. To format before you
  commit, install the same hook with [pre-commit](https://pre-commit.com):

  ```sh
  pipx install pre-commit
  pre-commit install
  ```

  `pre-commit run --all-files` formats everything once. If the check fails,
  its log shows the diff to apply.
- CI also runs clang-tidy with the checks in `.clang-tidy`. Only the
  `bugprone-*` and `clang-analyzer-*` findings fail it; the rest are advice
  in the log.
- Keep comments to a minimum. Code that needs a comment to be understood is
  usually better renamed or restructured. License lines stay.
- Use US English spelling in code, documentation and commit messages.
- `WebGPUDefinitions.json` and `extensions/` are the source of the device's
  subtypes, parameters and extensions. A new parameter is added there, not
  only read in C++.
- Report problems through `reportMessage`, not `printf` or `std::cerr`.

## Compatibility

[COMPATIBILITY.md](COMPATIBILITY.md) describes what the device promises to
applications. A pull request that changes any of the following says so in its
description and adds a line to [CHANGELOG.md](CHANGELOG.md):

- the extensions, subtypes, parameters, properties or frame channels the
  device accepts or reports
- the `WEBGPU_MATERIAL_SLANG` parameters or the shader interfaces an
  override is written against
- environment variables, the library name or the files an install produces
- the pinned SlangKit commit, the ANARI SDK version or the WebGPU
  implementation the device is tested with

## Commits and pull requests

- Write the commit summary as one or two plain sentences that describe the
  change. No prefixes or tags.
- Keep a pull request to one topic. Mechanical changes such as a rename go in
  their own commit, apart from changes in behavior.
- Fill in the pull request template. Say what you ran, on which platform, and
  whether the GPU tests ran or were skipped.
- CI must pass.

Reviews follow [REVIEW.md](REVIEW.md).

## AI assistance

AI tools are welcome under the same expectations VTK sets in its AI policy:

- Review generated code as if you wrote it, and be ready to explain it during
  review without pasting a tool's answer.
- Commit under your own name. Do not add a tool as a co-author.
- Say in the pull request how AI was used.
- Keep generated comments and documentation as short as you would write them
  yourself.

## License

anari-webgpu is distributed under the Apache License 2.0. By submitting a
contribution, you agree to license it under the same terms, as
[GitHub's terms of service](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service#6-contributions-under-repository-license)
describe. New source files start with the two license lines the existing
files use.

## Security

Please do not report a vulnerability in a public issue. See
[SECURITY.md](SECURITY.md).
