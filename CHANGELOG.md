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

### Fixed

- On macOS the installed library finds SlangKit and Slang next to itself.
  Its run path was `$ORIGIN`, which only Linux understands.
- The tests find the device library on Linux and Windows.
