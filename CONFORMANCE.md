# Conformance

The [ANARI conformance test suite](https://github.com/KhronosGroup/ANARI-SDK/tree/next_release/cts)
(CTS) renders a catalog of 331 test cases through the ANARI API and compares
each image with the one the SDK's reference device, helide, renders for the
same case. A channel passes when its SSIM is at least 0.7 and its PSNR at
least 20 dB. A case is skipped when the device does not report an extension
the case needs, or when helide could not render ground truth for it.

## Results

anari-webgpu `1dd0ad3`, run on 2027-01-01:

| Run | Passed | Failed | Skipped |
| --- | --- | --- | --- |
| GPU (Dawn on Metal) | 257 | 23 | 51 |
| Software (`ANARI_WEBGPU_DISABLE=1`) | 257 | 23 | 51 |
| GPU, one sample per image (`--no-accumulation`) | 267 | 13 | 51 |

The device reports `KHR_FRAME_ACCUMULATION`, so the CTS renders every color
image as 16 accumulated frames, and the device shifts each frame within the
pixel. The first two rows are that default run: its images have smooth edges,
and helide's, which does not accumulate, have hard ones. The third row renders
each image once, as helide does.

On the GPU, 257 of the 280 cases that have ground truth pass. By category:

| Category | Passed | Failed | Skipped |
| --- | --- | --- | --- |
| camera | 14 | 0 | 2 |
| frame | 11 | 0 | 5 |
| geometry | 90 | 4 | 1 |
| instance | 1 | 0 | 0 |
| light | 0 | 0 | 43 |
| material | 76 | 10 | 0 |
| renderer | 11 | 0 | 0 |
| sampler | 51 | 0 | 0 |
| synchronization | 2 | 0 | 0 |
| volume | 1 | 9 | 0 |

The software renderer passes and fails the same cases. Every case's scores
are in [conformance/gpu.txt](conformance/gpu.txt),
[conformance/software.txt](conformance/software.txt) and
[conformance/gpu-single-sample.txt](conformance/gpu-single-sample.txt).

## Failures

**Open cylinder ends (4 cases, every run).** `cylinder_axis_view` with
`caps` `none` and `first`, and `cylinder_interior` with `none` and `second`,
look into a cylinder through an end that the spec leaves open. anari-webgpu
leaves it open. helide builds cylinders from Embree cone curves and does not
read `caps`, so its ground truth shows that end closed. The same tests pass
for every `caps` value that closes the viewed end.

**Volumes (9 of 10 cases, every run).** helide ray marches volumes from a
randomly jittered start, so its images at the default sampling rate are
noisy, and anari-webgpu's deterministic marcher cannot match the noise
(color SSIM 0.57 to 0.67, PSNR 12 to 16 dB). Their depth matches, above
82 dB. With `volumeSamplingRate=10` for both devices, all 10 cases pass on
the GPU, with color PSNR from 23.2 to 37.3 dB
([conformance/volume-sampling-rate-10.txt](conformance/volume-sampling-rate-10.txt)).

**Lit `physicallyBased` triangles with smooth edges (10 cases, accumulated
runs only).** The eight `pbr_alpha_mode` cases and `pbr_base_color` with a
constant color and with `attribute0` light 16 colored triangles with a
directional light and an ambient radiance of 1. helide does not implement
lights and shows the base color under the ambient light alone. anari-webgpu
adds the directional light, so its triangles are brighter, and the case
scores 21.0 dB rendered once (23.2 dB for `attribute0`), just above the 20 dB
limit. Accumulated, the difference between smooth and hard edges along the
triangles takes it to 18.4 dB (19.4 dB). These cases pass in the run with
`--no-accumulation`. The other cases lose PSNR to their edges the same way,
`matte_color` for one goes from 44 to 23 dB, but stay above the limit.

## Skipped cases

No case is skipped for an extension the device lacks. The 51 skipped cases
have no ground truth, because helide does not implement lights (43 cases),
the normal and albedo frame channels (5), the omnidirectional camera (2) or
the isosurface geometry (1). The device implements all of them. Against
ground truth from the SDK's halcyon device instead, on the GPU:

- **Lights: 38 of 43 pass**
  ([conformance/lights-halcyon.txt](conformance/lights-halcyon.txt)). All 14
  directional, point and spot cases pass, all 13 ring cases and 11 of the 12
  quad cases. In the quad case that fails, the light is in view: halcyon
  draws the light's rectangle, and anari-webgpu does not draw lights. The 4
  hdri cases fail on the background. Their environment is a checkerboard of
  a few texels, which halcyon shows with hard texel edges and anari-webgpu
  filters linearly (PSNR 16 to 19 dB). The triangles that the environment
  lights match halcyon's to within 6 of 255.
- **Normal and albedo channels: 5 of 5 pass**
  ([conformance/channels-halcyon.txt](conformance/channels-halcyon.txt)).
- **Omnidirectional camera and isosurface: no reference.** halcyon
  implements neither. The device's own tests check them against values
  worked out by hand (`tests/test_omnidirectional.cpp`,
  `tests/test_isosurface.cpp`).

The CTS has no cases for the `unstructured` and `nanovdb` spatial fields.
`tests/test_fields.cpp` covers them.

## How these results were made

- anari-webgpu `1dd0ad3`, Release, against the ANARI SDK `e4d1987` (0.17.0)
  and Dawn release `v20261210.185708`, the versions CI uses.
- The CTS, helide and halcyon from the ANARI SDK `next_release` at
  `47b22af`. Later commits up to `e0e371d` change neither the CTS nor how
  helide renders. helide used Embree 4.5.0.
- A Mac mini with an Apple M4 Pro, macOS 27.2.1.
- The CTS defaults: 256x256, the `default` renderer, `ambientRadiance` 1,
  and 16 accumulated frames on a device that supports accumulation. Of
  helide, halcyon and anari-webgpu, helide does not.

Ground truth is generated for each run, not stored. With the device library
and its SlangKit library on the library path:

```sh
anariCts generate --workdir run
anariCts run webgpu --workdir run
anariCts report run --all

# One sample per image, in a copy of the work directory
anariCts run webgpu --no-accumulation --workdir run-single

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
