# vendored code

Local copies of code that cannot be pulled as part of the swiftpm build.

## json

This is https://github.com/nlohmann/json/releases/download/v3.11.3/json.tar.xz

## metal-cpp

This comes from https://developer.apple.com/metal/cpp/ specifically:

- https://developer.apple.com/metal/cpp/files/metal-cpp_macOS15_iOS18-beta.zip

Note that `metal-cpp.patch` has been applied to the contents of that zip.

## fmt

This is https://github.com/fmtlib/fmt.git tag 12.1.0

## SPM CUDA dependencies (Linux only)

CMake fetches these automatically. For SwiftPM on Linux, run `scripts/setup-spm-cuda-deps.sh`:

| Dependency | Version | Source |
|------------|---------|--------|
| CCCL | v3.1.3 | https://github.com/NVIDIA/cccl |
| cudnn-frontend | v1.16.0 | https://github.com/NVIDIA/cudnn-frontend |
| CUTLASS | v4.3.5 | https://github.com/NVIDIA/cutlass |
| NVTX | v3.1.1 | https://github.com/NVIDIA/NVTX |
