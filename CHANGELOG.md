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
- `KHR_RENDERER_BACKGROUND_IMAGE`: the renderer's `background` can be a 2D
  array.
- `KHR_FRAME_ACCUMULATION`: a frame with `accumulation` set averages the
  samples of successive renders until an object is committed.
- `KHR_FRAME_COMPLETION_CALLBACK`: a frame calls `frameCompletionCallback`
  when a render finishes.
- `KHR_LIGHT_QUAD` and `KHR_LIGHT_RING`: area lights, sampled at 16 points
  each and without shadows. The device now takes 64 light samples, up from
  32 lights.
- `KHR_LIGHT_HDRI`: an environment that lights surfaces diffusely and shows
  behind them.
- `KHR_GEOMETRY_ISOSURFACE`: the surfaces of a spatial field at a list of
  values.
- `KHR_CAMERA_OMNIDIRECTIONAL`: a camera that sees every direction, as a
  longitude and latitude image.
- `KHR_SPATIAL_FIELD_UNSTRUCTURED`: a field of tetrahedra, hexahedra, wedges
  and pyramids, for volumes and isosurfaces. A volume renders the cells
  themselves: rays walk the mesh from cell to cell and integrate the transfer
  function over each stretch, so cells of very different sizes keep their
  detail and no sampling rate applies. An isosurface reads the field from a
  regular grid that it is sampled onto when it is committed.
- `KHR_SPATIAL_FIELD_NANOVDB`: a field from a NanoVDB grid of floats. The
  build downloads the NanoVDB headers from OpenVDB 14.0.0, and an install
  includes their license.

### Changed

- The device asks the adapter for its largest buffer and storage binding
  sizes, so fields and meshes larger than WebGPU's default 128 MiB fit where
  the hardware allows.
- A material with `alphaMode` `blend` is translucent: its surfaces are
  composited in depth order with each other, with what lies behind them and
  with the background, whatever order they are in the world. The GPU
  renderer used to draw them opaque, and the software renderer kept their
  alpha without blending. `channel.depth` and the id channels report the
  nearest surface, blended or not.
- The GPU renderer applies the `opacity` parameter of `matte` and
  `physicallyBased`, also for `alphaMode` `mask`. It used to read only the
  alpha of the color.
- The opacity of `matte` is always multiplied by the alpha of its color. The
  software renderer did that only when the color came from a sampler.
- The GPU renderer interpolates `vertex.normal` across a triangle with a
  `matte` material, as it did for `physicallyBased` and as the software
  renderer does. It used to shade the triangle with the average of its three
  normals.

- Configure stops when it finds no WebGPU implementation. The build without
  one had not compiled since the device moved to the current WebGPU API, and
  the bundled `webgpu.h` stub it used is removed. A build linked to Dawn
  still falls back to the software renderer at run time.
- SlangKit is pinned at `a26cc9e` on its `main`. The previous pin did not
  build on Windows. The generated WGSL changed with SlangKit's interfaces, but
  the conformance test suite renders the same images. A shading override
  compiles against SlangKit's new interface versions: hooks 2, surface 2 and
  volume 3 (they were 1). The installed SlangKit library is now versioned
  (`libSlangKit.0.dylib`, `libSlangKit.so.0`). An Emscripten build uses only
  the precompiled WGSL and does not link the Slang compiler.
- `WEBGPU_BACKEND` is a string (`dawn`, `wgpu-native` or empty). It was
  declared as a boolean option. When it is empty, Dawn is preferred.

### Fixed

- On macOS the installed library finds SlangKit and Slang next to itself.
  Its run path was `$ORIGIN`, which only Linux understands.
- The tests find the device library on Linux and Windows.
