# Android Actions runner

A Linux amd64 image for disposable GitHub Actions runners. It extends the
[official runner](https://github.com/actions/runner) and keeps its
`/home/runner/run.sh` entry point for Actions Runner Controller (ARC).
Jobs run as UID 1001. Each container has a writable Android SDK and Gradle
home. No persistent tool volume, host Docker socket or KVM device is required.

## Build and test

Use a Docker builder with BuildKit and Linux amd64 support. Building downloads
the Android tools and accepts the Android SDK licenses. Build only if you can
accept those terms. Allow space for the extracted SDK, system image and build cache.

```sh
make test
```

The build runs `tools/check.sh` without network access. The test target repeats
the checks in a fresh container with capabilities dropped and privilege
escalation disabled. Neither command registers a runner or publishes an image.

## What jobs can reuse

| Workload | Included tools |
| --- | --- |
| Android | Temurin 17, Gradle 9.9.4 wrapper distribution, Android command-line tools, platform tools, API 35, Build Tools 36.0.0, NDK 27.1.12297006 and CMake 3.22.1 |
| Instrumentation | Android emulator, API 34 Google APIs x86_64 system image and native libraries |
| Container builds | Docker CLI, Buildx, QEMU with software emulation, SeaBIOS, SSH and a verified Flatcar 4757.2.6 disk |
| Releases | Node 26, npm, GitHub CLI, jq, binutils and Android signing tools |
| Kubernetes validation | kubectl 1.34.0 with Kustomize, kubeconform 0.8.0, uv 0.14.0 and Python with PyYAML 6.0.3 and PyJWT 2.15.1 with cryptography |

## Adopt the image

Pin the built image by digest in ARC. Preserve the image PATH and run
`/home/runner/run.sh`. Remove job steps that reinstall tools listed above.
Check each application workflow on a disposable runner before changing
release jobs. Keep signing keys, tokens and cluster credentials out of the
image and build context.

- Keep using `./gradlew`. The wrapper finds the distribution for the exact URL
  in `tools/gradle-wrapper.properties` under `$GRADLE_USER_HOME/wrapper/dists`.
  Cache project dependencies and task outputs separately.
- Create a fresh AVD for each emulator job and pass `-accel off` on hosts
  without KVM. The image contains no existing AVD or user data.
- Docker jobs still need a daemon. The image starts none. Create a job-local
  overlay with `qemu-img create -f qcow2 -F qcow2 -b "$FLATCAR_IMAGE" vm.qcow2 30G`.
  Start the guest with `-accel tcg` and a temporary SSH key. Use the system
  QEMU and Buildx paths. Never write changes into the base disk.
- Run `python3`, `kubectl` and `kubeconform` directly. The validation Python
  environment is under `/opt/validation`. Schema downloads can still require
  network access.

Update the runner tag and digest together. When changing Gradle, update the
wrapper properties, wrapper JAR checksum and the offline check together.
Android platform tools, the emulator and Ubuntu packages may change when
rebuilding without cache. Pin the resulting image digest for deployment.

## CI and publication

GitHub-hosted Ubuntu jobs run for pull requests and pushes to `master` only.
Pull requests build and test with read-only permissions. After a merge, the
push job rebuilds and tests the merged commit before publishing to GHCR.
It pushes `ghcr.io/richardsamuels/android-runner-image:sha-<full-commit-sha>`
and updates `latest` only if that commit is still the tip of `master`.
Use the digest printed by the push when updating ARC. Package visibility
and pull access are managed in GHCR.

## Shared build cache

CI imports BuildKit cache metadata from the most recent `latest` image.
The first build has no cache. Only a successful push to master updates
the shared layers. Pull requests can reuse them without writing to GHCR.
Forks pull anonymously and build from scratch when the package is private.

BuildKit tracks each installer separately. Changing the smoke test or
Gradle wrapper keeps the SDK layer reusable. The fresh-container smoke
test always runs, even when every build step hits the cache. To use the
same cache locally, run the following after authenticating to GHCR if
the package is private.

```sh
make test CACHE_IMAGE=ghcr.io/richardsamuels/android-runner-image:latest
```
