# Versioning and compatibility

An application reaches anari-webgpu only through the ANARI API, so the
device's interface is what it accepts and reports through that API. This page
lists that interface, how it is versioned, and what is deliberately left out.

## Version numbers

anari-webgpu follows [semantic versioning](https://semver.org). The version
is in `CMakeLists.txt` and is reported by the device properties `version`,
`version.major`, `version.minor`, `version.patch` and `version.name`.

anari-webgpu is at 0.1.0 and has no tagged release yet. Until 1.0, a minor
version (0.1 to 0.2) may change or remove something listed below, and a patch
version does not. From 1.0 on, a breaking change needs a new major version.

Every change an application could notice is recorded in
[CHANGELOG.md](CHANGELOG.md).

## What the interface is

| Part | Where | Notes |
| --- | --- | --- |
| Library name | `anariLoadLibrary("webgpu")`, file `anari_library_webgpu` | Device subtype `default` |
| ANARI extensions | The device's `extension` property | Listed in `WebGPUDefinitions.json` |
| Object subtypes and parameters | `WebGPUDefinitions.json`, `extensions/` | Queried with `anariGetObjectSubtypes` and `anariGetParameterInfo` |
| Frame channels | `channel.color`, `channel.depth`, `channel.primitiveId`, `channel.objectId`, `channel.instanceId`, `channel.normal`, `channel.albedo` | Types as listed in the README |
| Vendor extension `WEBGPU_MATERIAL_SLANG` | `slang.*` parameters on `matte` and `physicallyBased` | See below |
| Device parameters | `webgpu.instance`, `webgpu.adapter`, `webgpu.device`, `webgpu.queue` | Lets an application share its own WebGPU objects |
| Frame properties | `webgpu.uploadedBytes` (`UINT64`) | Bytes of scene data the last frame uploaded |
| Environment variables | `ANARI_WEBGPU_DISABLE` | `ANARI_WEBGPU_DISABLE=1` forces the software renderer |
| Install layout | The device library and the SlangKit and Slang libraries it loads, in one directory | |

The device does not install headers or a CMake package. Nothing links
against it directly.

## Shading overrides

A `WEBGPU_MATERIAL_SLANG` override is Slang source written against SlangKit's
shared interfaces (`IMaterial`, `ILightingModel`, `INormalModifier`,
`ISurfaceOutput`, `IVertexModifier`, `IShaderHooks`). Those interfaces are
versioned by SlangKit's `k*InterfaceVersion` constants, described in
[SlangKit's compatibility page](https://github.com/sankhesh/SlangKit). When
anari-webgpu moves to a SlangKit commit that increments one of them, the
changelog says so, and it is a minor version change before 1.0.

An override module can check a constant at compile time:

```slang
import slangkit_shading;

void requireShadingInterface()
{
  static_assert(kShadingInterfaceVersion == 3, "written for shading interface 3");
}
```

What an override sees is part of the interface too: `SurfaceSample` is in
view space, and `LightSample.irradiance` is irradiance in W/m² on a surface
facing the light.

## Dependencies

| Dependency | Tested with | Notes |
| --- | --- | --- |
| ANARI SDK | `next_release` at `e4d1987` (0.17.0) | Older releases are untested |
| SlangKit | The commit in `CMakeLists.txt` | Fetched at configure time unless an installed one is found |
| Slang | The release SlangKit pins, 2026.13.1 | Needed at run time only for shading overrides |
| Dawn | Release `v20261210.185708` | CI on every platform |
| wgpu-native | Not tested | The build looks for it, but nothing checks that it works |

The default shading is precompiled to WGSL and embedded in the library, so a
frame without overrides needs no Slang at run time.

## What is not stable

- **Images.** Pixels can change with any version, with the WebGPU
  implementation and with the GPU. The GPU and software renderers aim to
  agree, not to match bit for bit.
- **Generated WGSL.** `generated/` changes whenever a shader, SlangKit or
  Slang changes.
- **Diagnostics.** The text of status messages can change. Shader compile
  errors come from Slang.
- **C++ sources.** Everything in this repository other than the items in the
  table above is internal.

## Platforms

CI builds and tests each of these on every pull request:

| Platform | Architecture | Compiler | GPU tests in CI |
| --- | --- | --- | --- |
| Linux (Ubuntu 24.04) | x86_64 | GCC | Run, through Dawn on Vulkan with Mesa's software driver (lavapipe) |
| macOS 15 | arm64, x86_64 | Apple Clang | Run, through Dawn on the runner's Metal device |
| Windows | x86_64 | MSVC | Skipped: the runner has no Direct3D 12 adapter that Dawn uses |

On every platform the software renderer and the shader tests run. The GPU
tests are `test_slang_material` and `test_buffer_cache`.

Linux x86_64 also runs the software renderer under AddressSanitizer and
UndefinedBehaviorSanitizer with Clang.

CI also builds the device for WebAssembly with Emscripten 7.0.5 and
publishes that build as the live render on the website. Nothing tests it in
a browser automatically. The web build has no Slang compiler, so
`WEBGPU_MATERIAL_SLANG` overrides are not available there.

The minimum requirements are CMake 3.22 and a C++17 compiler.
