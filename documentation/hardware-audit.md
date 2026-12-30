# BytesStudio workstation hardware audit

Observed on 2026-12-29, Asia/Manila. The machine-readable snapshot is [config/workstation.json](../config/workstation.json). The workspace already contained a HyperFrames project, a pinned npm installation, a portable FFmpeg build and a storage configuration. The audit used fresh synthetic media to test FFmpeg and left the existing production files alone.

| Component | Observed | Evidence |
| --- | --- | --- |
| OS | Windows 11 Pro x64, 26H2, build 26300.10251 | Windows CIM reports Windows 11 Pro, and the registry provides 26H2 and revision 10251. The legacy registry `ProductName` field reads Windows 10 Pro. |
| CPU | Intel Pentium Gold G6405, 4.10 GHz, 2 physical cores, 4 logical processors | `Win32_Processor`. HyperFrames reports four processors under its CPU check. |
| CPU instructions | SSE4.1 and SSE4.2 available. AVX, AVX2 and AVX-512F unavailable. | Windows `IsProcessorFeaturePresent` and [Intel specifications](https://www.intel.com/content/www/us/en/products/sku/201901/intel-pentium-gold-g6405-processor-4m-cache-4-10-ghz/specifications.html). |
| Physical memory | 16 GiB installed in two 8 GiB modules at 2400 MT/s. About 15.84 GiB visible and 6.50 GiB free at the Windows sample. | `Win32_PhysicalMemory` and `Win32_OperatingSystem`. Free memory is a snapshot. |
| GPU | **NVIDIA Quadro M4000**, 8,192 MiB GDDR5, Maxwell, compute capability **5.2**. The brief expected a Quadro P4000, Pascal 6.1. | `nvidia-smi`, [NVIDIA legacy CUDA GPU table](https://developer.nvidia.com/cuda/gpus/legacy), [Quadro M4000 data sheet](https://images.nvidia.com/content/pdf/quadro/data-sheets/75509_DS_NV_Quadro_M4000_US_NV_HR.pdf). |
| GPU driver | 582.99, WDDM, 8,133 MiB reported free at the sample. The CUDA 13.0 banner describes the driver interface. | `nvidia-smi` banner and GPU query. `nvcc` and a standard toolkit installation were absent from the checked locations. [NVIDIA CUDA architecture matrix](https://docs.nvidia.com/datacenter/tesla/drivers/latest/cuda-toolkit-driver-and-architecture-matrix.html). |
| Local storage | `C:\` NTFS, 237.40 GiB total, 67.27 GiB free. `E:\` was exposed as removable storage. | `System.IO.DriveInfo`. Render and cache paths are on `C:` for the baseline. |
| Archive storage | `Y:\BytesStudio` is defined in the existing storage configuration. The drive was absent from the audit session. | `Get-PSDrive`, `System.IO.DriveInfo` and [config/storage.json](../config/storage.json). Archive integration remains optional. |

CIM and the PowerShell 7, WinGet and uv entry points required a read-only run outside the restricted shell to confirm their host state. Windows PowerShell 5.1 remains available. See the [software inventory](software-inventory.md) for application and Python details.

## FFmpeg and FFprobe tests

The workspace build is Gyan FFmpeg and FFprobe `8.0.1-full_build`. FFmpeg exposes H.264, HEVC, AV1 and VP9 decoders, AAC and PCM audio, ProRes and FFV1 intermediates, libass subtitle rendering, loudness normalization, silence, black-frame and freeze detection, and scene-change filtering. Hardware methods shown by `-hwaccels` include CUDA, D3D11VA, D3D12VA, DXVA2, QSV, OpenCL, Vulkan, AMF and VAAPI. These lists describe build features.

The runtime test encoded FFmpeg's built-in `testsrc2` pattern at 1280×720, 30 fps for two seconds, then checked each result with FFprobe and decoded it with `-xerror`.

| Encoder | Stream verified | Encode and decode |
| --- | --- | --- |
| `h264_nvenc` | H.264 Main, 8-bit `yuv420p`, 60 frames, 2.000 s | Passed |
| `hevc_nvenc` | HEVC Main, 8-bit `yuv420p`, 60 frames, 2.000 s | Passed |
| `libx264` | H.264 High, 8-bit `yuv420p`, 60 frames, 2.000 s | Passed |

The generated clips are under `cache/phase1-ffmpeg-a510a279/`. This probe used software decoding. Hardware decode, peak memory and sustained throughput remain untested. NVIDIA lists both 8-bit encoders for the Quadro M4000 and excludes HEVC 10-bit and AV1 encoding for this card. [NVIDIA Video Encode and Decode Support Matrix](https://developer.nvidia.com/video-encode-decode-support-matrix).

## Blender and browser readiness

Blender was absent from PATH, the installed-app probes and the checked workspace and vendor locations. The target is the Blender 4.5.18 LTS Windows x64 build. EEVEE via OpenGL is the first test, followed by Cycles CPU and a separate CUDA-only render with the GPU explicitly selected. The CPU supports SSE4.2 and has two physical cores, below Blender's published four-core minimum. The vendor lists OpenGL support for the M4000, and a frame render must confirm that the installed driver exposes the required graphics features. [Blender 4.5 LTS](https://www.blender.org/releases/4-5/), [Blender hardware requirements](https://www.blender.org/download/requirements/), [Blender Windows builds](https://builder.blender.org/download/daily/), [Cycles 4.5 GPU guide](https://docs.blender.org/manual/id/4.5/render/cycles/gpu_rendering.html).

HyperFrames 0.10.81 reported `ok: true` and `renderReady: true` with the installed Chrome path, workspace frame cache and explicit `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH`. It rejected the workspace executables when provided through PATH alone. Node 26.15.1 meets its declared runtime requirement. Telemetry, update checks and auto-install were disabled for the probe. Kokoro and whisper.cpp were missing, and Docker readiness was unavailable in the audit shell. The installed CLI identifies FFmpeg 8.1.2 as its loudness reference. Record the exact build for loudness comparisons. A new browser render and representative frame review remain pending.

## Phase 1 defaults

- Queue one heavy job at a time and begin HyperFrames tests with one worker. The Phase 1 probes used 720p30. For new productions, the [automatic production policy](../AGENTS.md) now selects 960 x 540 previews, 1920 x 1080 finals and 24 FPS where supported; preserve explicit project requirements and existing approved timing. Historical probe results and workstation presets remain unchanged.
- Use 8-bit H.264 NVENC where the active binary passes its probe. Keep libx264 as the software fallback and HEVC as a separate compatible-delivery option.
- Keep renders, caches and models local during production. Treat 20 GiB of free disk as an initial operating reserve. Measure actual consumption before longer renders and model downloads.
- Start speech processing on CPU with wheels that run on SSE4.2 hardware. Test actual model inference before treating CPU INT8 as available, and use authored dialogue or recorded voice when a speech backend is unavailable.
- Keep AI GPU workloads disabled until the selected build passes both architecture inspection and a representative model run on compute capability 5.2. [Compatibility matrix](compatibility-matrix.md).
