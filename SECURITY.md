# Security policy

## Reporting a vulnerability

Report a vulnerability privately through GitHub: open the repository's
**Security** tab and choose **Report a vulnerability**. Please do not open a
public issue or pull request for it.

Include the anari-webgpu commit or version, the platform, the WebGPU
implementation, and the smallest ANARI program or scene that shows the
problem.

Expect an acknowledgment within a week. Once a fix is ready, we agree on a
disclosure date with you and credit you in the advisory unless you prefer
otherwise.

## Supported versions

anari-webgpu has no tagged release yet. Fixes land on `main`. Once releases
exist, the latest release also receives security fixes.

## What to expect from anari-webgpu

The device runs inside an application and renders the scene that application
describes, some of which may come from that application's users.

**In scope.** Memory errors, crashes and unbounded resource use in the
device's own code for any sequence of ANARI calls with valid handles: array
sizes and index values that do not match, missing or mistyped parameters,
degenerate geometry, extreme frame sizes.

**Shared arrays.** ANARI lets an application share its own memory with the
device. The device reads as many elements as the application declared. An
application that declares more than it owns is at fault, as with any ANARI
device.

**Shading overrides.** `WEBGPU_MATERIAL_SLANG` compiles Slang source that the
application passes in and runs the result on the GPU. The Slang compiler is a
compiler and not a sandbox, and a shader can make a frame arbitrarily slow.
An application that takes shader source from an untrusted party should treat
it as it would any other untrusted code. Problems in Slang belong
[upstream](https://github.com/shader-slang/slang/security), and problems in
SlangKit in [its repository](https://github.com/sankhesh/SlangKit/security).

**The WebGPU implementation is trusted.** The device passes the buffers and
generated WGSL to Dawn, wgpu-native or the browser, which validate them.
Reports about those belong with their projects.

**Environment.** `ANARI_WEBGPU_DISABLE` turns the GPU path off.
`SLANGKIT_DUMP_DIR` makes SlangKit write shader source and options to disk in
plain text. Anyone who controls the environment of the process controls
both.

## Supply chain

- SlangKit is fetched at a commit recorded in `CMakeLists.txt`, and it
  verifies its Slang download against a SHA-256 hash.
- CI builds the ANARI SDK from a pinned commit and verifies the Dawn release
  it downloads against a SHA-256 hash.
- Release files come with checksums and a build provenance attestation; see
  [RELEASING.md](RELEASING.md).
- GitHub Actions are pinned by commit, and Dependabot proposes their updates.
- CodeQL analyzes the C++ sources and the workflows on every pull request.
