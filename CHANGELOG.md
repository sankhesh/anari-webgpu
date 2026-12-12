# Changelog

Changes that an application using anari-webgpu could notice. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
follow the policy in [COMPATIBILITY.md](COMPATIBILITY.md).

anari-webgpu has no tagged release yet. Changes made before this file was
started are in the Git history.

## Unreleased

### Added

- A WebAssembly build with Emscripten that renders with the browser's
  WebGPU, and a live render page built from it.
- Contributor, security and compatibility documentation.
- An install includes the license under `share/anari-webgpu/licenses`.

### Changed

- Configure stops when it finds no WebGPU implementation. The build without
  one had not compiled since the device moved to the current WebGPU API, and
  the bundled `webgpu.h` stub it used is removed. A build linked to Dawn
  still falls back to the software renderer at run time.
- SlangKit is pinned at `7234bdd`, the head of its build hardening pull
  request, because the previous pin does not build on Windows. Only SlangKit's
  build changed, so the shaders and the generated WGSL are the same. The
  installed SlangKit library is now versioned (`libSlangKit.0.dylib`,
  `libSlangKit.so.0`). Move the pin to SlangKit's `main` once that pull
  request merges.
- `WEBGPU_BACKEND` is a string (`dawn`, `wgpu-native` or empty). It was
  declared as a boolean option. When it is empty, Dawn is preferred.

### Fixed

- On macOS the installed library finds SlangKit and Slang next to itself.
  Its run path was `$ORIGIN`, which only Linux understands.
- The tests find the device library on Linux and Windows.
