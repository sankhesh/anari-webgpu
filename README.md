# anari-webgpu

[![CI](https://github.com/sankhesh/anari-webgpu/actions/workflows/ci.yml/badge.svg)](https://github.com/sankhesh/anari-webgpu/actions/workflows/ci.yml)
[![CodeQL](https://github.com/sankhesh/anari-webgpu/actions/workflows/codeql.yml/badge.svg)](https://github.com/sankhesh/anari-webgpu/actions/workflows/codeql.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

An [ANARI](https://www.khronos.org/anari/) device that renders with
[WebGPU](https://www.w3.org/TR/webgpu/). WebGPU sits on top of Metal, Vulkan
and Direct3D 12, so one device and one set of shaders cover macOS, Linux and
Windows on any vendor's GPU. Any ANARI application loads it by the library
name `"webgpu"`.

- **Desktop and web from one code base.** The same sources build a native
  device and a WebAssembly one that renders with the browser's WebGPU. Of the
  ANARI devices the ANARI SDK lists, it is the only one we know of that runs
  in a browser.
- **One code path for every GPU.** Surfaces, round geometry and volumes are
  rendered in WebGPU compute passes. Nothing is specific to a vendor or an
  operating system.
- **Runs without a GPU.** When no WebGPU device is available at run time, a
  built-in software renderer draws the same scene, so headless machines and
  CI still produce images.
- **Programmable shading.** Materials, lighting models and hooks can be
  replaced with [Slang](https://shader-slang.org) types at run time, through
  the interfaces the device shares with VTK in
  [SlangKit](https://github.com/sankhesh/SlangKit).

Website, gallery and live renders: <https://sankhesh.github.io/anari-webgpu/>

| Platform | GPU API under WebGPU | Tested in CI |
|----------|----------------------|--------------|
| macOS arm64 and x86_64 | Metal | Yes |
| Linux x86_64 | Vulkan | Yes |
| Windows x86_64 | Direct3D 12 | Yes |
| Web browsers (WebAssembly) | The browser's WebGPU | Built in CI; see the live render on the website |

## Supported ANARI object types

| Object         | Subtypes                                                  |
|----------------|-----------------------------------------------------------|
| Camera         | `perspective`, `orthographic`, `omnidirectional`          |
| Geometry       | `triangle`, `quad`, `sphere`, `cylinder`, `cone`, `curve`, `isosurface` |
| Material       | `matte`, `physicallyBased`                                |
| Sampler        | `image1D`, `image2D`, `image3D`, `primitive`, `transform` |
| Light          | `directional`, `point`, `spot`, `quad`, `ring`, `hdri`    |
| Spatial field  | `structuredRegular`, `unstructured`, `nanovdb`            |
| Volume         | `transferFunction1D`                                      |
| Renderer       | `default`                                                 |
| Instance       | `transform`                                               |

## Building

You need:

| Dependency | Version | Notes |
|------------|---------|-------|
| CMake | 3.22 or newer | |
| C++17 compiler | GCC, Clang, Apple Clang or MSVC | |
| Python 3 | | Used by the ANARI SDK's code generator at configure time |
| [ANARI SDK](https://github.com/KhronosGroup/ANARI-SDK) | 0.17.0 (`next_release`) | Provides the `anari` CMake package and helium |
| [Dawn](https://dawn.googlesource.com/dawn) | A recent [release package](https://github.com/google/dawn/releases) | The WebGPU implementation. CI uses `v20261210.185708` |
| [SlangKit](https://github.com/sankhesh/SlangKit) | Fetched by CMake | Downloads its pinned Slang release |
| [NanoVDB](https://www.openvdb.org) | Fetched by CMake | Header only, from OpenVDB 14.0.0. It reads the grid of a `nanovdb` field. Set `ANARI_WEBGPU_NANOVDB_INCLUDE_DIR` to use a copy you have |

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DWEBGPU_BACKEND=dawn \
  "-DCMAKE_PREFIX_PATH=<anari-sdk-install>;<dawn-package>"
cmake --build build
ctest --test-dir build --output-on-failure
cmake --install build --prefix <prefix>
```

The build produces the device library, `anari_library_webgpu`, and a few
example programs. The install puts the library next to the SlangKit and Slang
libraries it loads.

Each rendering test runs on the software renderer, with
`ANARI_WEBGPU_DISABLE=1`, and again on the GPU renderer as `<name>_gpu`. The
`_gpu` tests, `test_slang_material` and `test_buffer_cache` need a GPU device
and are reported as skipped without one.

Configure stops if it finds no WebGPU implementation. It uses Dawn when
`find_package(Dawn)` succeeds, and otherwise looks for
[wgpu-native](https://github.com/gfx-rs/wgpu-native) under
`WGPU_NATIVE_DIR`; set `WEBGPU_BACKEND` to `dawn` or `wgpu-native` to insist
on one. The wgpu-native path is not tested. A build linked to Dawn still
renders on a machine without a GPU, through the software renderer.

## Building for the web

With [Emscripten](https://emscripten.org) 7.0.5 and an ANARI SDK built as
static libraries for it, the same sources build a static device and the live
render in `site/live`:

```sh
emcmake cmake -S . -B build-wasm -DCMAKE_BUILD_TYPE=Release \
  "-DCMAKE_PREFIX_PATH=<anari-sdk-wasm-install>" \
  -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=BOTH
cmake --build build-wasm
python3 -m http.server -d build-wasm/live
```

`.github/workflows/pages.yml` has the SDK's configure options. In the browser
the device renders on the calling thread and waits for the GPU through JSPI
(the default) or Asyncify (`-DANARI_WEBGPU_LIVE_ASYNC=ASYNCIFY`), so a page
needs no threads and no cross-origin isolation headers. `anariLoadLibrary`
cannot load a static device; `site/live/live.cpp` shows how to create it from
the library's entry point. Shading overrides are not available there, because
the Slang compiler is not part of the web build.

## Running the examples

```sh
# Let ANARI find the device library
export LD_LIBRARY_PATH=build:<anari-sdk-install>/lib:$LD_LIBRARY_PATH      # Linux
export DYLD_LIBRARY_PATH=build:<anari-sdk-install>/lib:$DYLD_LIBRARY_PATH  # macOS

./build/anari_webgpu_example   # writes triangle.ppm
./build/pbr_surface_demo       # physically based spheres
./build/scivis_volume_demo     # a transfer-function volume
```

Set `ANARI_WEBGPU_DISABLE=1` to render with the software renderer.

## Using the device in your application

```c
#include <anari/anari.h>

// Status callback (optional but recommended)
void statusFunc(const void *userData, ANARIDevice device,
    ANARIObject source, ANARIDataType sourceType,
    ANARISeverity severity, ANARIStatusCode code,
    const char *message) {
  fprintf(stderr, "[ANARI] %s\n", message);
}

int main() {
  // Load the library - ANARI looks for libanari_webgpu on the library path
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, NULL);
  ANARIDevice device = anariNewDevice(lib, "default");
  anariCommitParameters(device, device);

  // --- Build a scene ---

  // Geometry
  float positions[] = {
    -0.5f, -0.5f, -2.0f,
     0.5f, -0.5f, -2.0f,
     0.0f,  0.5f, -2.0f,
  };
  ANARIArray1D posArr = anariNewArray1D(
      device, positions, NULL, NULL, ANARI_FLOAT32_VEC3, 3);

  ANARIGeometry geom = anariNewGeometry(device, "triangle");
  anariSetParameter(device, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariCommitParameters(device, geom);

  // Material
  ANARIMaterial mat = anariNewMaterial(device, "matte");
  float color[] = {0.9f, 0.6f, 0.2f, 1.0f};
  anariSetParameter(device, mat, "color", ANARI_FLOAT32_VEC4, color);
  anariCommitParameters(device, mat);

  // Surface = geometry + material
  ANARISurface surf = anariNewSurface(device);
  anariSetParameter(device, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(device, surf, "material", ANARI_MATERIAL, &mat);
  anariCommitParameters(device, surf);

  // World
  ANARIWorld world = anariNewWorld(device);
  ANARIArray1D surfArr = anariNewArray1D(
      device, &surf, NULL, NULL, ANARI_SURFACE, 1);
  anariSetParameter(device, world, "surface", ANARI_ARRAY1D, &surfArr);
  anariCommitParameters(device, world);

  // Camera
  ANARICamera cam = anariNewCamera(device, "perspective");
  float pos[] = {0, 0, 0}, dir[] = {0, 0, -1}, up[] = {0, 1, 0};
  float fovy = 1.047f, aspect = 800.0f / 600.0f;
  anariSetParameter(device, cam, "position",  ANARI_FLOAT32_VEC3, pos);
  anariSetParameter(device, cam, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(device, cam, "up",        ANARI_FLOAT32_VEC3, up);
  anariSetParameter(device, cam, "fovy",      ANARI_FLOAT32, &fovy);
  anariSetParameter(device, cam, "aspect",    ANARI_FLOAT32, &aspect);
  anariCommitParameters(device, cam);

  // Renderer
  ANARIRenderer ren = anariNewRenderer(device, "default");
  float bg[] = {0.1f, 0.1f, 0.1f, 1.0f};
  anariSetParameter(device, ren, "background", ANARI_FLOAT32_VEC4, bg);
  anariCommitParameters(device, ren);

  // Frame
  ANARIFrame frame = anariNewFrame(device);
  uint32_t size[] = {800, 600};
  ANARIDataType colorType = ANARI_UFIXED8_VEC4;
  anariSetParameter(device, frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(device, frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(device, frame, "renderer", ANARI_RENDERER, &ren);
  anariSetParameter(device, frame, "camera",   ANARI_CAMERA,   &cam);
  anariSetParameter(device, frame, "world",    ANARI_WORLD,    &world);
  anariCommitParameters(device, frame);

  // Render
  anariRenderFrame(device, frame);
  anariFrameReady(device, frame, ANARI_WAIT);

  // Read back pixels
  uint32_t w, h;
  ANARIDataType pType;
  const void *pixels = anariMapFrame(
      device, frame, "channel.color", &w, &h, &pType);
  // ... use pixel data ...
  anariUnmapFrame(device, frame, "channel.color");

  // Cleanup
  anariRelease(device, frame);
  anariRelease(device, ren);
  anariRelease(device, cam);
  anariRelease(device, world);
  anariRelease(device, surfArr);
  anariRelease(device, surf);
  anariRelease(device, geom);
  anariRelease(device, mat);
  anariRelease(device, posArr);
  anariRelease(device, device);
  anariUnloadLibrary(lib);

  return 0;
}
```

## Architecture

The device is structured following the **helium** framework from the ANARI SDK:

```
WebGPULibrary          (anari::LibraryImpl)
 └─ WebGPUDevice       (helium::BaseDevice)
     ├─ Frame           (helium::BaseFrame)  ← orchestrates rendering
     ├─ World           (Object)
     │   ├─ Instance    (Object)  ← holds transform + Group
     │   └─ Group       (Object)  ← holds Surfaces, Volumes, Lights
     ├─ Surface         (Object)  ← Geometry + Material pair
     ├─ Geometry        (Object)  ← triangle, quad, sphere, cylinder, cone, curve
     ├─ Material        (Object)  ← matte, physicallyBased
     ├─ Camera          (Object)  ← perspective, orthographic
     ├─ Light           (Object)  ← directional, point, spot
     ├─ Renderer        (Object)  ← background color, ambient
     └─ Array1D/2D/3D  (helium arrays)
```

When `renderFrame()` is called, the `Frame` object:

1. Attempts to use WebGPU GPU rasterization if a `WGPUDevice` is available.
2. Falls back to a built-in software rasterizer otherwise.
3. Writes RGBA pixel data into a CPU-side buffer that the application can map.

## WebGPU rendering pipeline

The GPU path renders with compute passes:

- A clear pass fills the color and depth buffers with the background.
- Each surface runs a depth pass, which keeps the nearest depth of each pixel
  with an atomic minimum, then a color pass that shades the fragments at that
  depth. A thread rasterizes one triangle, or ray casts one sphere, cylinder,
  cone or curve segment across its screen bounds, so round geometry has exact
  silhouettes, depth and normals.
- Uniform buffers carry the transforms, the material and ambient radiance, and
  up to 64 light samples in view space. A directional, point or spot light is
  one sample. A quad light emits from a 4 by 4 grid of points and a ring light
  from 16 points on the ring, so each takes 16 samples, and each point dims
  with the cosine of the angle to the light's normal. No light casts shadows,
  and a quad or ring light that is in view is not drawn.
- An `hdri` light adds the diffuse light of its environment, which is kept as
  nine spherical harmonics coefficients, to the ambient term. It has no
  specular reflection. Pixels that no surface covers show the environment,
  filtered linearly, unless the light's `visible` parameter is false. One
  `hdri` light is used.
- Surfaces whose material has `alphaMode` `blend` are drawn after the opaque
  ones by depth peeling: a layer is one depth pass and one color pass over
  those surfaces, which finds the nearest fragments behind the previous layer
  and blends them front to back. A frame peels eight layers, and fragments
  behind the eighth are left out. Spheres, cylinders, cones and curves
  contribute the point where the view ray enters them and the point where it
  leaves. The software renderer sorts the fragments of each pixel instead and
  has no layer limit.
- Volumes are ray marched against the depth of the opaque surfaces. Blended
  surfaces are composited over the volumes, so one that lies behind or inside
  a volume shows in front of it.
- The color and depth buffers are read back with `MapAsync`.

### Buffer caching

Scene data stays on the GPU between frames. A geometry keeps its position,
normal and index buffers, a surface its color buffer, an image sampler its
texels, a spatial field its voxels and a volume its transfer function tables.
A buffer is uploaded again only when its object is committed with changed
parameters or one of its arrays is unmapped, so a frame that only moves the
camera, a light or an instance uploads nothing. An application that changes
the memory of a shared array has to map and unmap the array to signal it; the
device does not look at the memory otherwise.

The compute pipelines belong to the frame and survive a commit of it, so
resizing a frame only reallocates its pixel buffers.

The frame property `webgpu.uploadedBytes` (`UINT64`) reports how many bytes of
scene data the last frame uploaded.

## Frame channels

Besides `channel.color` and `channel.depth`, a frame can map:

- `channel.primitiveId`, `channel.objectId` and `channel.instanceId`
  (`UINT32`). A primitive reports its index, or its entry in the geometry's
  `primitive.id` array when that is set. Surfaces, volumes and instances
  report their `id`, and a volume's primitive is 0. Pixels that hit nothing,
  and objects without an `id`, read `0xFFFFFFFF`.
- `channel.normal` (`FIXED16_VEC3` or `FLOAT32_VEC3`), the world-space
  shading normal.
- `channel.albedo` (`UFIXED8_VEC3`, `UFIXED8_RGB_SRGB` or `FLOAT32_VEC3`), the
  unlit material color.

The color pass writes them next to the color into one extra per-pixel buffer,
which is sized to the frame only when it asks for one of these channels.

## Isosurfaces and the omnidirectional camera

An `isosurface` geometry is turned into triangles on the host: each cell of
its field is cut into six tetrahedra, and the surface runs through the
tetrahedra whose corners lie on both sides of the value. The triangles take
their normals from the field's gradient, are lit from both sides, and are made
again only when the geometry or its field changes. A primitive is the surface
of one value, so `primitive.color`, the other primitive attributes and
`primitive.id` have one entry per `isovalue`.

An `omnidirectional` camera renders the six faces of a cube around its
position, each at a quarter of the frame's width, and looks every pixel of the
frame up in them. The middle of the image is the camera's `direction`, the
image runs to the right and up from there, and its top row is straight `up`.
A frame with this camera takes about six times as long as one with a
perspective camera.

## Unstructured and NanoVDB fields

### Unstructured

An `unstructured` field takes tetrahedra, hexahedra, wedges and pyramids
(`cell.type` 10, 12, 13 and 14) with `vertex.data` or `cell.data`. Without
`cell.type`, a cell's type follows from its number of vertices.

A volume renders the cells themselves. Each cell is split into tetrahedra, and
a ray walks from one tetrahedron to the next through the face they share, so
it visits exactly the cells it crosses, however much their sizes differ. A
bounding volume hierarchy over the faces on the outside of the mesh finds
where a ray enters. The same search runs each time a ray leaves the mesh, which
covers holes, meshes in several pieces and a camera inside the mesh. This
follows Sahistan et al., "Ray-traced Shell Traversal of Tetrahedral Meshes for
Direct Volume Visualization" (IEEE VIS 2021), with the search over the outside
faces done in the compute shader, since WebGPU has no ray tracing hardware to
give it to.

The value is linear inside a tetrahedron, so it is linear along the stretch
of the ray inside one. The transfer function is integrated over that stretch
from a table instead of being sampled at steps. The opacity of a stretch is
exact whatever its length, a thin feature of the transfer function cannot fall
between two samples, and `volumeSamplingRate` has no effect on these volumes.

On an Apple M4 Pro, a 1024 x 1024 frame of a translucent volume, where every
ray crosses the whole mesh, takes these times. About 17 ms of each is the cost
of a frame of that size with nothing in it.

| Hexahedra | Tetrahedra | Frame    |
| --------- | ---------- | -------- |
| 32,768    | 0.2 M      | 25 ms    |
| 262,144   | 1.6 M      | 35 ms    |
| 1,000,000 | 6.0 M      | 48 ms    |
| 2,097,152 | 12.6 M     | 57 ms    |

What to know about it:

- A hexahedron becomes six tetrahedra, a wedge three and a pyramid two, and
  the value is linear in each of them, not trilinear in the cell. A
  quadrilateral face is cut along the diagonal from its vertex with the lowest
  index, so two cells that share the face cut it the same way.
- Vertices at the same position count as one when the device looks for the
  neighbor behind a face, so cells that each bring their own vertices still
  connect. A face without a match, such as one next to a hanging node, is
  treated as the outside of the mesh. The picture stays right, and each such
  face costs a search.
- The mesh takes 32 bytes per tetrahedron and 16 per vertex on the GPU. The
  device asks the adapter for its largest buffer. With WebGPU's default limit
  of 128 MiB, which applies when the application passes in its own device,
  that is room for about four million tetrahedra. A mesh that does not fit
  renders from the regular grid described next, and the device says so in a
  performance warning.
- The software renderer walks the same mesh with the same code path on the
  CPU.

An isosurface of an unstructured field reads the field from a regular grid
that the cells are sampled onto when the field is committed. The grid covers
the cells' bounding box with about eight voxels per cell, at least 32,768 and
at most 4,096,000 in all, so an isosurface loses detail where cells are much
smaller than their neighbors. A point outside every cell has no value, and
the isosurface stops at the boundary.

### NanoVDB

A `nanovdb` field takes one grid of floats, as NanoVDB 32 writes it. It is
copied onto a regular grid over the grid's bounding box when it is committed,
so it renders with the code that `structuredRegular` uses and a sparse grid
takes the memory of a dense one. A box of more than 2^26 voxels is read at
every second or third voxel, and the device says so in a warning. Grids of
other value types and grids that are rotated or sheared are not read.

The `cubic` filter is not implemented. A field that asks for it is filtered
linearly.

## Frame and renderer features

- The renderer's `background` is a color (`FLOAT32_VEC4`) or an image
  (`ARRAY2D`), which is stretched over the frame with linear filtering.
- With the frame parameter `accumulation` set, each `anariRenderFrame` adds a
  sample that is shifted within the pixel, and the color channel holds the
  average of the samples, so edges become smooth over a few frames. For a
  fixed point color channel each sample is clamped to what the channel can
  show before it is averaged, which keeps the edge of an overexposed surface
  from resolving too bright. The other channels hold the last sample.
  Committing any object starts again from the first sample, which is the
  image a frame without accumulation renders.
- The frame calls `frameCompletionCallback` with
  `frameCompletionCallbackUserData` when a render finishes. The call comes
  from the device's render thread, before `anariFrameReady` reports the frame
  as ready. The callback can map arrays and query and map its frame, also
  while the application waits in `anariFrameReady(ANARI_WAIT)`.

## Shaders

The device's Slang shaders live in `shaders/`: `clear`, `raster`, `pbr` and
`volume`, with the helper module `anari_raster_common`.
They import SlangKit's shared modules (`slangkit_surface`, `slangkit_shading`,
`slangkit_hooks`, `slangkit_intersect` for round geometry and
`slangkit_volume` for the ray march). `generated/` holds their WGSL, compiled with the default
specializations and embedded in the device, so the default shading needs no
Slang at run time. After editing a shader, run the `anari_webgpu_update_wgsl`
target and commit `generated/`; the `test_generated_wgsl_up_to_date` test fails
while they differ.

## Shading overrides (`WEBGPU_MATERIAL_SLANG`)

On the GPU path, a `matte` or `physicallyBased` material can replace parts
of the shader with Slang types implementing SlangKit's interfaces (module
`slangkit_shading`): `slang.material` (`IMaterial`), `slang.lighting`
(`ILightingModel`), `slang.normal` (`INormalModifier`), `slang.output`
(`ISurfaceOutput`: discard, final color, depth), `slang.vertex`
(`IVertexModifier`: vertex displacement) and `slang.hooks` (`IShaderHooks`
from `slangkit_hooks`: typed insertion points in the vertex and fragment
stages). The
material's own parameters keep feeding the defaults (`HostDrivenMaterial`).
Fields of the override types are set as `slang.<path>` parameters:

```cpp
const char *module = R"(
module my_materials;
import slangkit_shading;
public struct Tinted : IMaterial {
  float4 tint;
  public MaterialSample evaluate(SurfaceSample s) {
    MaterialSample m = HostDrivenMaterial().evaluate(s);
    m.baseColor *= tint.rgb;
    return m;
  }
};)";
float tint[] = {1.f, 0.5f, 0.5f, 1.f};
anariSetParameter(device, mat, "slang.source", ANARI_STRING, module);
anariSetParameter(device, mat, "slang.material", ANARI_STRING, "Tinted");
anariSetParameter(device, mat, "slang.material.tint", ANARI_FLOAT32_VEC4, tint);
anariCommitParameters(device, mat);
```

Parameters must be plain data (scalars, vectors, `FLOAT32_MAT2/3/4`,
column-major); fields without a value are zero. `SurfaceSample` is in view
space, and `LightSample.irradiance` is the irradiance the light delivers at
normal incidence (W/m²), so a Lambertian model divides it by π, as SlangKit's
`LambertLighting` does. An override that fails to
compile is reported once and the default shading is used. Overrides need
runtime Slang and the GPU path; software rendering ignores them (with a
warning).

To check an override module without the device, run SlangKit's `skc`
against the shader it customizes, for example `skc -I shaders
shaders/raster.slang -m my_materials.slang -s IMaterial=Tinted`. It reports
Slang errors, and WGSL errors when a `tint` executable is available (`--tint`).
When
`SLANGKIT_DUMP_DIR` is set, every Slang compile writes a reproducer bundle
there (`anari_slang_raster/`, `anari_slang_pbr/`), which `skc --replay
<bundle> -m my_materials.slang` recompiles with an edited module.

## Project documents

- [CONTRIBUTING.md](CONTRIBUTING.md): building, testing and what a pull
  request needs
- [COMPATIBILITY.md](COMPATIBILITY.md): what the device promises to
  applications, and the platforms and dependency versions it is tested with
- [CHANGELOG.md](CHANGELOG.md): changes an application could notice
- [CONFORMANCE.md](CONFORMANCE.md): results of the ANARI conformance test
  suite
- [REVIEW.md](REVIEW.md): what a review checks
- [AGENTS.md](AGENTS.md): instructions for AI coding agents
- [SECURITY.md](SECURITY.md): reporting a vulnerability
- [RELEASING.md](RELEASING.md): how a release is made
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md): what we expect of everyone who
  takes part, and how to report a concern

## License

Apache-2.0. See [LICENSE](LICENSE) for details. The library is compiled with
the NanoVDB headers of [OpenVDB](https://www.openvdb.org), which are also under
Apache-2.0. An install puts both licenses in `share/anari-webgpu/licenses`.
