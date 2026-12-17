# Conformance

The [ANARI conformance test suite](https://github.com/KhronosGroup/ANARI-SDK/tree/next_release/cts)
(CTS) renders a catalog of 331 test cases through the ANARI API and compares
each image with the one the SDK's reference device, helide, renders for the
same case. A channel passes when its SSIM is at least 0.7 and its PSNR at
least 20 dB. A case is skipped when the device does not report an extension
the case needs, or when helide could not render ground truth for it.

## Results

anari-webgpu `a63d939`, run on 2026-12-16:

| Renderer | Passed | Failed | Skipped |
| --- | --- | --- | --- |
| GPU (Dawn on Metal) | 263 | 13 | 55 |
| Software (`ANARI_WEBGPU_DISABLE=1`) | 261 | 15 | 55 |

On the GPU, 263 of the 276 cases that have ground truth pass. By category:

| Category | Passed | Failed | Skipped |
| --- | --- | --- | --- |
| camera | 14 | 0 | 2 |
| frame | 9 | 0 | 7 |
| geometry | 90 | 4 | 1 |
| instance | 1 | 0 | 0 |
| light | 0 | 0 | 43 |
| material | 86 | 0 | 0 |
| renderer | 10 | 0 | 1 |
| sampler | 51 | 0 | 0 |
| synchronization | 1 | 0 | 1 |
| volume | 1 | 9 | 0 |

Every case's scores are in [conformance/gpu.txt](conformance/gpu.txt) and
[conformance/software.txt](conformance/software.txt).

## Failures

**Open cylinder ends (4 cases, both renderers).** `cylinder_axis_view` with
`caps` `none` and `first`, and `cylinder_interior` with `none` and `second`,
look into a cylinder through an end that the spec leaves open. anari-webgpu
leaves it open. helide builds cylinders from Embree cone curves and does not
read `caps`, so its ground truth shows that end closed. The same tests pass
for every `caps` value that closes the viewed end.

**Volumes (9 of 10 cases, both renderers).** helide ray marches volumes from
a randomly jittered start, so its images at the default sampling rate are
noisy, and anari-webgpu's deterministic marcher cannot match the noise
(color SSIM 0.57 to 0.67, PSNR 12 to 16 dB). Their depth matches, above
82 dB. With `volumeSamplingRate=10` for both devices, all 10 cases pass on
the GPU, with color PSNR from 22.9 to 36.7 dB
([conformance/volume-sampling-rate-10.txt](conformance/volume-sampling-rate-10.txt)).

**Partly transparent materials (2 cases, software renderer only).**
`matte_opacity/0.5` and `pbr_opacity/0.5` set `alphaMode` `blend` with an
opacity of 0.5. The software renderer's images differ from helide's (SSIM
0.77, PSNR 14 dB). The GPU renderer passes both.

## Skipped cases

36 cases need an extension the device does not implement:

| Extension | Cases |
| --- | --- |
| `KHR_LIGHT_RING` | 13 |
| `KHR_LIGHT_QUAD` | 12 |
| `KHR_LIGHT_HDRI` | 4 |
| `KHR_CAMERA_OMNIDIRECTIONAL` | 2 |
| `KHR_FRAME_COMPLETION_CALLBACK` | 2 |
| `KHR_FRAME_ACCUMULATION` | 1 |
| `KHR_GEOMETRY_ISOSURFACE` | 1 |
| `KHR_RENDERER_BACKGROUND_IMAGE` | 1 |

The other 19 cases have no ground truth, because helide does not implement
directional, point or spot lights, or the normal and albedo frame channels.
The device implements all five. Against ground truth from the SDK's halcyon
device instead, all 14 light cases the device can run pass
([conformance/lights-halcyon.txt](conformance/lights-halcyon.txt)), and so do
all 5 normal and albedo cases
([conformance/channels-halcyon.txt](conformance/channels-halcyon.txt)). These
supplementary runs used the GPU renderer.

## How these results were made

- anari-webgpu `a63d939`, Release, against the ANARI SDK `e4d1987` (0.17.0)
  and Dawn release `v20261210.185708`, the versions CI uses.
- The CTS, helide and halcyon from the ANARI SDK `next_release` at
  `47b22af`. Later commits up to `e0e371d` change neither the CTS nor how
  helide renders. helide used Embree 4.5.0.
- A Mac mini with an Apple M4 Pro, macOS 27.2.1.
- The CTS defaults: 256x256, the `default` renderer, `ambientRadiance` 1,
  and 16 accumulated frames on a device that supports accumulation. Of
  helide, halcyon and anari-webgpu, only halcyon does.

Ground truth is generated for each run, not stored. With the device library
and its SlangKit library on the library path:

```sh
anariCts generate --workdir run
anariCts run webgpu --workdir run
anariCts report run --all

# The supplementary runs
anariCts generate --filter "volume/*" -p volumeSamplingRate=10 --workdir run-volume
anariCts run webgpu --filter "volume/*" -p volumeSamplingRate=10 --workdir run-volume
anariCts generate --device halcyon --filter "light/*" -p ignoreAmbientLighting=false --workdir run-lights
anariCts run webgpu --filter "light/*" -p ignoreAmbientLighting=false --workdir run-lights
```

The normal and albedo run uses `--device halcyon` with the filters
`frame/frame_normal_channel` and `frame/frame_albedo_channel` in one work
directory. `anariCts report run --html run.html` writes an HTML report with
the ground truth, result and difference images of each failure.
