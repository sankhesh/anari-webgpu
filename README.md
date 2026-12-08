# ANARI WebGPU Device

An [ANARI](https://www.khronos.org/anari/) device implementation that uses
[WebGPU](https://www.w3.org/TR/webgpu/) as its rendering backend. The device
follows the same helium-based architecture as the example devices in the ANARI
SDK and can be loaded at runtime by any ANARI application via the library name
`"webgpu"`.

When a WebGPU-capable GPU is available (through **wgpu-native** or **Dawn**),
geometry is rasterized on the GPU. If no WebGPU implementation is found at build
time or at runtime, the device automatically falls back to a built-in software
rasterizer so that scenes can still be rendered without a GPU.

## Supported ANARI object types

| Object         | Subtypes                                                  |
|----------------|-----------------------------------------------------------|
| Camera         | `perspective`, `orthographic`                             |
| Geometry       | `triangle`, `quad`, `sphere`, `cylinder`, `cone`, `curve` |
| Material       | `matte`, `physicallyBased`                                |
| Sampler        | `image1D`, `image2D`, `image3D`, `primitive`, `transform` |
| Light          | `directional`, `point`, `spot`                            |
| Spatial field  | `structuredRegular`                                       |
| Volume         | `transferFunction1D`                                      |
| Renderer       | `default`                                                 |
| Instance       | `transform`                                               |

## Dependencies

The following must be available before building.

| Dependency | Minimum version | Notes |
|------------|-----------------|-------|
| CMake      | 3.16            |       |
| C++17 compiler | GCC 9+, Clang 10+, MSVC 2019+ | |
| ANARI SDK  | 0.16.0          | Provides the `anari` CMake package (headers, helium framework, and the `anari_generate_queries` CMake function) |
| **One of:**                             |||
| wgpu-native | 0.19+          | Preferred native WebGPU backend. Download from https://github.com/gfx-rs/wgpu-native/releases |
| Dawn       | latest          | Google's WebGPU implementation. Build from https://dawn.googlesource.com/dawn |
| Emscripten | 3.1+            | For browser/WASM builds; WebGPU support is built-in |

> **Note:** If neither wgpu-native nor Dawn is available, the project still
> compiles and links using a bundled header stub. The device will work in
> software-rasterization mode only.

## Building

### 1. Install the ANARI SDK

If you have already built and installed the ANARI SDK, make sure the install
prefix is in your `CMAKE_PREFIX_PATH`, or pass `-Danari_DIR=<path>` when
configuring.

### 2. Configure with CMake

```bash
# --- Option A: software-only (no WebGPU library required) ---
cmake --preset default

# --- Option B: with wgpu-native ---
export WGPU_NATIVE_DIR=/path/to/wgpu-native
cmake --preset wgpu-native

# --- Option C: with Dawn ---
export DAWN_DIR=/path/to/dawn/install
cmake --preset dawn

# --- Option D: manual configuration ---
cmake -B ../bld/manual -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DWGPU_NATIVE_DIR=/path/to/wgpu-native \
  -Danari_DIR=/path/to/anari-sdk/install/lib/cmake/anari-0.16.0
```

### 3. Build

```bash
cmake --build ../bld/default      # or whichever preset you chose
```

The build produces:

- `libanari_webgpu.so` (Linux) / `libanari_webgpu.dylib` (macOS) / `anari_webgpu.dll` (Windows) — the ANARI device library
- `anari_webgpu_example` — a small demo that renders a colored triangle to a PPM file

### 4. Install (optional)

```bash
cmake --install ../bld/default --prefix /desired/install/path
```

## Running the example

```bash
# Make sure the device library is discoverable
export LD_LIBRARY_PATH=../bld/default:$LD_LIBRARY_PATH   # Linux
# or
export DYLD_LIBRARY_PATH=../bld/default:$DYLD_LIBRARY_PATH  # macOS

./anari_webgpu_example
# Writes triangle.ppm in the current directory
```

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
     ├─ Material        (Object)  ← matte diffuse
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
  up to 32 directional, point and spot lights in view space.
- Volumes are ray marched afterward, against the surface depth.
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

## License

Apache-2.0. See [LICENSE](LICENSE) for details.

`external/webgpu/webgpu.h`, the stub used when no WebGPU implementation is
found, is derived from
[webgpu-native/webgpu-headers](https://github.com/webgpu-native/webgpu-headers)
and stays under its BSD-3-Clause license; see
[external/webgpu/LICENSE](external/webgpu/LICENSE).
