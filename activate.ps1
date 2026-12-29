#requires -Version 7.0
param([switch]$NoLocation, [switch]$Quiet)
$studioRoot = $PSScriptRoot
$studioConfig = Get-Content (Join-Path $studioRoot 'config/workstation.json') -Raw | ConvertFrom-Json
$storageConfig = Get-Content (Join-Path $studioRoot 'config/storage.json') -Raw | ConvertFrom-Json
$env:BYTES_STUDIO_HOME = $studioRoot
$env:BYTES_STUDIO_SHARED = $storageConfig.storage.shared
$env:BLENDER_PATH = [IO.Path]::GetFullPath((Join-Path $studioRoot $studioConfig.tools.blender.path))
$env:HYPERFRAMES_FFMPEG_PATH = [IO.Path]::GetFullPath((Join-Path $studioRoot $studioConfig.tools.ffmpeg.path))
$env:HYPERFRAMES_FFPROBE_PATH = [IO.Path]::GetFullPath((Join-Path $studioRoot $studioConfig.tools.ffmpeg.ffprobePath))
$env:HYPERFRAMES_BROWSER_PATH = $studioConfig.tools.hyperframes.browserPath
$studioFfmpegBin = Split-Path $env:HYPERFRAMES_FFMPEG_PATH -Parent
# Only normalize our own entry; preserve all Windows and user PATH entries.
$studioOtherPaths = @($env:PATH -split ';' | Where-Object { $_.TrimEnd('\','/') -ine $studioFfmpegBin.TrimEnd('\','/') })
$env:PATH = (@($studioFfmpegBin) + $studioOtherPaths) -join ';'
if (-not $NoLocation) { Set-Location -LiteralPath $studioRoot }
if (-not $Quiet) { Write-Host "BytesStudio activated: $studioRoot (NAS available: $(Test-Path -LiteralPath $env:BYTES_STUDIO_SHARED))" -ForegroundColor Green }
