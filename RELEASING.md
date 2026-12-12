# Releasing anari-webgpu

A release is a tag on `main`. The release workflow builds the archives from
that tag, and a maintainer publishes them. Nothing is published
automatically.

## What a release contains

| File | Contents |
| --- | --- |
| `anari-webgpu-<version>-<platform>.tar.gz` or `.zip` | An install tree: the device library with Dawn linked in, the SlangKit and Slang libraries it loads, `skc`, and the licenses |
| `anari-webgpu-<version>.tar.gz` | The sources at the tag |
| `SHA256SUMS` | A checksum for every file above |

The platforms are `linux-x86_64`, `macos-arm64`, `macos-x86_64` and
`windows-x86_64`, the ones Dawn publishes packages for. An application uses
an archive by putting its library directory on the path ANARI searches
(`LD_LIBRARY_PATH`, `DYLD_LIBRARY_PATH` or `PATH`) and calling
`anariLoadLibrary("webgpu")`. The archive does not contain the ANARI SDK.

Every file is covered by a build provenance attestation, which records the
commit and workflow that produced it. Anyone can verify a download:

```sh
gh attestation verify anari-webgpu-<version>-linux-x86_64.tar.gz --repo sankhesh/anari-webgpu
```

## Before tagging

1. Decide the version from [COMPATIBILITY.md](COMPATIBILITY.md).
2. Set the version in `project()` in `CMakeLists.txt`.
3. In `CHANGELOG.md`, rename `## Unreleased` to `## <version> - <date>` and
   start a new, empty `## Unreleased` above it. The workflow takes the
   release notes from that section and fails if it is missing.
4. Check that `COMPATIBILITY.md` names the ANARI SDK, SlangKit and Dawn
   versions the release was tested with.
5. Merge those changes to `main` through a pull request, and wait for CI.

## Tagging

```sh
git switch main && git pull
git tag -s v<version> -m "anari-webgpu <version>"
git push origin v<version>
```

The tag must be `v` followed by the version in `CMakeLists.txt`; the workflow
stops if they differ.

## Publishing

The workflow finishes with a draft release that holds the files and the
notes. Read the notes, download an archive and try it, then publish the draft
from the repository's Releases page.

If something is wrong, delete the draft and the tag, fix the problem on
`main`, and tag again. Once a release is published, do not move its tag: fix
the problem in a new patch version.
