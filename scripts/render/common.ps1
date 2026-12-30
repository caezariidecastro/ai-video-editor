#requires -Version 7.0
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:StudioRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
. "$script:StudioRoot/activate.ps1" -NoLocation -Quiet
$script:Workstation = Get-Content "$script:StudioRoot/config/workstation.json" -Raw | ConvertFrom-Json
$script:Storage = Get-Content "$script:StudioRoot/config/storage.json" -Raw | ConvertFrom-Json
$script:NodePath = (Get-Command node.exe -CommandType Application).Source
$script:HyperFramesPath = [IO.Path]::GetFullPath((Join-Path $script:StudioRoot $script:Workstation.tools.hyperframes.cliPath))

function Write-RenderJson([string]$Path, $Value) {
    $temporary = "$Path.$([guid]::NewGuid().ToString('N')).tmp"
    $Value | ConvertTo-Json -Depth 60 | Set-Content -LiteralPath $temporary -Encoding utf8NoBOM
    [IO.File]::Move($temporary, $Path, $true)
}

function Assert-RenderPath([string]$Path, [string]$Root, [switch]$MustExist) {
    if (-not [IO.Path]::IsPathFullyQualified($Path) -or $Path.StartsWith('\\') -or $Path.Substring(2).Contains(':')) {
        throw "Expected a local absolute path without alternate data streams: $Path"
    }
    $full = [IO.Path]::GetFullPath($Path).TrimEnd('\','/')
    $base = [IO.Path]::GetFullPath($Root).TrimEnd('\','/')
    if ($full -ine $base -and -not $full.StartsWith($base + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Path is outside the permitted directory $base : $full"
    }
    # Reject junctions/symlinks in every existing ancestor, including the configured root.
    $cursor = $full
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Reparse point is not permitted: $cursor" }
        }
        $parent = Split-Path -Path $cursor -Parent
        if ($parent -eq $cursor) { break }; $cursor = $parent
    }
    if ($MustExist -and -not (Test-Path -LiteralPath $full)) { throw "Required path is missing: $full" }
    return $full
}

function Invoke-RenderNative {
    param([string]$Executable, [string[]]$Arguments, [string]$Directory, [string]$LogBase, [int]$TimeoutSeconds = 3600, [switch]$DiskCapture)
    $workingRoot=(Get-Content "$env:BYTES_STUDIO_HOME/config/storage.json" -Raw | ConvertFrom-Json).storage.working
    $null=Assert-RenderPath $Directory $workingRoot -MustExist
    $null=Assert-RenderPath "$LogBase.command.json" $Directory
    if (-not (Test-Path -LiteralPath $Executable -PathType Leaf)) { throw "Executable missing: $Executable" }
    $record = [ordered]@{ executable=$Executable; arguments=@($Arguments); workingDirectory=$Directory; requestedAt=(Get-Date -Format o); processStarted=$false; exitCode=$null; status='prepared'; pid=$null }
    Write-RenderJson "$LogBase.command.json" $record
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName=$Executable; $start.WorkingDirectory=$Directory
    $start.UseShellExecute=$false; $start.CreateNoWindow=$true
    $start.RedirectStandardOutput=$true; $start.RedirectStandardError=$true
    foreach ($argument in $Arguments) { $start.ArgumentList.Add($argument) }
    # Process scope only. No machine PATH, policy, browser download, update or provider changes.
    $start.Environment['HYPERFRAMES_BROWSER_PATH']=$env:HYPERFRAMES_BROWSER_PATH
    $start.Environment['HYPERFRAMES_NO_TELEMETRY']='1'
    $start.Environment['HYPERFRAMES_NO_UPDATE_CHECK']='1'
    $start.Environment['HYPERFRAMES_NO_AUTO_INSTALL']='1'
    $start.Environment['HYPERFRAMES_EXTRACT_CACHE_DIR']="$env:BYTES_STUDIO_HOME/cache/hyperframes"
    $start.Environment['PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD']='1'
    if ($DiskCapture) {
        $start.Environment['PRODUCER_ENABLE_STREAMING_ENCODE']='false'
        $record.environmentOverrides=@{PRODUCER_ENABLE_STREAMING_ENCODE='false'}
    }
    $process=[Diagnostics.Process]::new(); $process.StartInfo=$start
    $timer=[Diagnostics.Stopwatch]::StartNew()
    try {
        if (-not $process.Start()) { throw 'Process.Start returned false' }
        $record.processStarted=$true; $record.pid=$process.Id; $record.status='running'; $record.startedAt=Get-Date -Format o
        Write-RenderJson "$LogBase.command.json" $record
        $stdoutFile=[IO.FileStream]::new("$LogBase.stdout.log",[IO.FileMode]::Create,[IO.FileAccess]::Write,[IO.FileShare]::Read,1,[IO.FileOptions]::Asynchronous)
        $stderrFile=[IO.FileStream]::new("$LogBase.stderr.log",[IO.FileMode]::Create,[IO.FileAccess]::Write,[IO.FileShare]::Read,1,[IO.FileOptions]::Asynchronous)
        try {
            $stdout=$process.StandardOutput.BaseStream.CopyToAsync($stdoutFile)
            $stderr=$process.StandardError.BaseStream.CopyToAsync($stderrFile)
            $nextHeartbeat=0
            while (-not $process.WaitForExit(1000)) {
                if ($timer.Elapsed.TotalSeconds -ge $TimeoutSeconds) {
                    $process.Kill($true); $process.WaitForExit(); $record.status='timed_out'; break
                }
                if ($timer.Elapsed.TotalSeconds -ge $nextHeartbeat) {
                    $record.elapsedSeconds=[Math]::Round($timer.Elapsed.TotalSeconds,3)
                    Write-RenderJson "$LogBase.command.json" $record
                    Write-Host "Rendering process $($process.Id): $([int]$timer.Elapsed.TotalSeconds)s; logs $LogBase"
                    $nextHeartbeat=$timer.Elapsed.TotalSeconds+20
                }
            }
            $null=$stdout.GetAwaiter().GetResult(); $null=$stderr.GetAwaiter().GetResult()
        } finally { $stdoutFile.Dispose(); $stderrFile.Dispose() }
        $record.exitCode=$process.ExitCode
        if ($record.status -ne 'timed_out') { $record.status=if ($process.ExitCode -eq 0) {'succeeded'} else {'failed'} }
    } catch {
        $record.status=if ($record.processStarted) {'failed'} else {'launch_failed'}
        $record.error=$_.Exception.Message
        throw
    } finally {
        $timer.Stop(); $record.elapsedSeconds=[Math]::Round($timer.Elapsed.TotalSeconds,3); $record.finishedAt=Get-Date -Format o
        Write-RenderJson "$LogBase.command.json" $record; $process.Dispose()
    }
    if ($record.status -ne 'succeeded') { throw "Native operation $($record.status), exit=$($record.exitCode). See $LogBase.stderr.log" }
    return [pscustomobject]$record
}

function Get-RenderJob([string]$ManifestPath, [string]$AuthorizationId) {
    if ($AuthorizationId -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]{0,150}$') { throw 'Invalid authorization identifier' }
    $configuration=Get-Content "$env:BYTES_STUDIO_HOME/config/workstation.json" -Raw | ConvertFrom-Json
    $storageSettings=Get-Content "$env:BYTES_STUDIO_HOME/config/storage.json" -Raw | ConvertFrom-Json
    $working=[IO.Path]::GetFullPath($storageSettings.storage.working)
    $ManifestPath=Assert-RenderPath $ManifestPath $working -MustExist
    $manifest=Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
    $allowed=@('schemaVersion','projectId','projectDirectory','engine','operation','sourcePath','outputDirectory','outputFile','width','height','frameRate','duration','preset','status','requireAudio','startFrame','endFrame','audioPath','segments','entryPath','encoder','captureMode')
    foreach ($property in $manifest.PSObject.Properties.Name) { if ($property -notin $allowed) { throw "Unsupported manifest property: $property" } }
    foreach ($property in @('schemaVersion','projectId','projectDirectory','engine','operation','sourcePath','outputDirectory','outputFile','width','height','frameRate','duration','preset','status','requireAudio')) {
        if ($property -notin $manifest.PSObject.Properties.Name) { throw "Missing manifest property: $property" }
    }
    if ($manifest.schemaVersion -ne 1 -or $manifest.projectId -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]{0,127}$') { throw 'Invalid schema or project identifier' }
    if ($manifest.engine -notin @('hyperframes','blender','ffmpeg')) { throw 'Unsupported engine' }
    $operations=@{hyperframes=@('render'); blender=@('frame','animation'); ffmpeg=@('transcode','assemble')}
    if ($manifest.operation -notin $operations[$manifest.engine]) { throw 'Unsupported rendering operation' }
    if ($manifest.preset -notin @('preview','final','diagnostic')) { throw 'Unsupported rendering preset' }
    if ($manifest.status -notin @('pending','prepared','running','verified','failed','blocked')) { throw 'Invalid job status' }
    foreach ($key in @('width','height')) {
        $value=$manifest.$key
        if ($value -isnot [long] -and $value -isnot [int]) { throw "Expected integer $key" }
        if ($value -lt 64 -or $value -gt 3840 -or $value % 2) { throw "Invalid $key" }
    }
    if (($manifest.frameRate -isnot [int] -and $manifest.frameRate -isnot [long]) -or $manifest.frameRate -notin @(24,25,30,48,50,60)) { throw 'Invalid frame rate' }
    if (($manifest.duration -isnot [int] -and $manifest.duration -isnot [long] -and $manifest.duration -isnot [double]) -or -not [double]::IsFinite([double]$manifest.duration) -or [double]$manifest.duration -le 0 -or [double]$manifest.duration -gt 7200) { throw 'Invalid duration' }
    if ($manifest.requireAudio -isnot [bool]) { throw 'requireAudio must be boolean' }
    if ('encoder' -in $manifest.PSObject.Properties.Name -and $manifest.encoder -notin @('h264_nvenc','libx264')) { throw 'Unsupported encoder' }
    if ('captureMode' -in $manifest.PSObject.Properties.Name -and ($manifest.engine -ne 'hyperframes' -or $manifest.captureMode -notin @('streaming','disk'))) { throw 'Unsupported capture mode' }
    $project=Assert-RenderPath $manifest.projectDirectory $working -MustExist
    if ((Split-Path $project -Leaf) -ine $manifest.projectId) { throw 'Project identifier must match its directory name' }
    $source=Assert-RenderPath $manifest.sourcePath $project -MustExist
    $outputDirectory=Assert-RenderPath $manifest.outputDirectory $project
    $renderRoot=Join-Path $project 'renders'; $exportRoot=Join-Path $project 'exports'
    if (-not ($outputDirectory.StartsWith($renderRoot+'\',[StringComparison]::OrdinalIgnoreCase) -or $outputDirectory -ieq $renderRoot -or $outputDirectory.StartsWith($exportRoot+'\',[StringComparison]::OrdinalIgnoreCase) -or $outputDirectory -ieq $exportRoot)) { throw 'Output must be under project renders/ or exports/' }
    if ($manifest.outputFile -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]{0,150}\.(mp4|png)$') { throw 'Invalid output filename' }
    $output=Assert-RenderPath (Join-Path $outputDirectory $manifest.outputFile) $project
    if ($manifest.engine -eq 'hyperframes' -and (-not (Test-Path $source -PathType Container) -or -not (Test-Path (Join-Path $source 'index.html') -PathType Leaf))) { throw 'HyperFrames source must be a directory containing index.html' }
    if ($manifest.engine -eq 'hyperframes') {
        $entry=Join-Path $source 'index.html'
        if ('entryPath' -in $manifest.PSObject.Properties.Name) {
            if ($manifest.entryPath -notmatch '^[a-zA-Z0-9_-]+\.html$') { throw 'Entry must be a local HTML filename' }
            $entry=Assert-RenderPath (Join-Path $source $manifest.entryPath) $source -MustExist
        }
        $html=Get-Content -LiteralPath $entry -Raw
        foreach ($dimension in @('width','height')) {
            if ($html -notmatch ('data-'+$dimension+'="'+$manifest.$dimension+'"')) { throw "Composition $dimension differs from manifest; use a reviewed matching viewport" }
        }
        if ($html -notmatch ('data-duration="'+([double]$manifest.duration).ToString([Globalization.CultureInfo]::InvariantCulture)+'"')) { throw 'Composition duration differs from manifest' }
    }
    if ($manifest.engine -eq 'blender') {
        if ([IO.Path]::GetExtension($source) -notin @('.py','.blend')) { throw 'Blender source must be reviewed Python or .blend' }
        if ('startFrame' -notin $manifest.PSObject.Properties.Name -or 'endFrame' -notin $manifest.PSObject.Properties.Name) { throw 'Blender frame range is required' }
        if ($manifest.startFrame -isnot [long] -and $manifest.startFrame -isnot [int]) { throw 'Invalid start frame' }
        if ($manifest.endFrame -isnot [long] -and $manifest.endFrame -isnot [int]) { throw 'Invalid end frame' }
        if ($manifest.startFrame -lt 1 -or $manifest.endFrame -lt $manifest.startFrame -or $manifest.endFrame -gt 432000) { throw 'Invalid Blender frame range' }
        if ($manifest.operation -eq 'frame' -and ($manifest.endFrame -ne $manifest.startFrame -or -not $output.EndsWith('.png'))) { throw 'Single frame operation requires one frame and PNG output' }
        if ($manifest.requireAudio) { throw 'Blender image jobs do not supply audio; use a reviewed FFmpeg job for mixing' }
        if ($manifest.operation -eq 'animation' -and [Math]::Abs(($manifest.endFrame-$manifest.startFrame+1)/$manifest.frameRate-$manifest.duration) -gt 0.001) { throw 'Blender range and duration differ' }
        if ($manifest.operation -eq 'animation') {
            $frameDirectory=Assert-RenderPath ([IO.Path]::ChangeExtension($output,'.frames')) $project
            if (Test-Path -LiteralPath $frameDirectory) {
                foreach ($frameArtifact in Get-ChildItem -LiteralPath $frameDirectory -Recurse -Force) { $null=Assert-RenderPath $frameArtifact.FullName $project -MustExist }
            }
        }
    }
    if (-not ($manifest.engine -eq 'blender' -and $manifest.operation -eq 'frame') -and -not $output.EndsWith('.mp4')) { throw 'Video operations require MP4 output' }
    if ($manifest.engine -eq 'ffmpeg') {
        $null=Assert-RenderPath $source $project -MustExist
        if ($manifest.operation -eq 'assemble') {
            if ('segments' -notin $manifest.PSObject.Properties.Name -or @($manifest.segments).Count -lt 1 -or @($manifest.segments).Count -gt 1000) { throw 'Assembly needs a bounded segment array' }
            foreach ($segment in $manifest.segments) {
                $segmentPath=Assert-RenderPath $segment $project -MustExist
                if ([IO.Path]::GetExtension($segmentPath) -ne '.mp4' -or $segmentPath.Contains("'")) { throw 'Unsupported assembly segment' }
            }
        }
        if ('audioPath' -in $manifest.PSObject.Properties.Name -and $manifest.audioPath) { $null=Assert-RenderPath $manifest.audioPath $project -MustExist }
    }
    $registry=Get-Content "$env:BYTES_STUDIO_HOME/config/render-authorizations.json" -Raw | ConvertFrom-Json
    $authorization=@($registry.jobs | Where-Object id -eq $AuthorizationId)
    if ($authorization.Count -ne 1) { throw 'Select one registered local execution authorization' }
    $authorization=$authorization[0]
    if ([IO.Path]::GetFullPath($authorization.projectDirectory) -ine $project -or [IO.Path]::GetFullPath($authorization.manifestPath) -ine $ManifestPath) { throw 'Authorization does not match project/manifest' }
    if ($authorization.manifestSha256 -ine (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash) { throw 'Manifest changed since review; review and register its new fingerprint' }
    if (-not $authorization.reviewedBy -or -not $authorization.authorizationSource -or @($authorization.inputs).Count -lt 1) { throw 'Review and authorization evidence is required' }
    foreach ($inputFile in $authorization.inputs) {
        $inputPath=Assert-RenderPath $inputFile.path $project -MustExist
        if ((Get-FileHash -LiteralPath $inputPath -Algorithm SHA256).Hash -ine $inputFile.sha256) { throw "Reviewed input changed: $inputPath" }
    }
    # Every executable/browser source and asset under the source directory must be reviewed.
    $reviewRoot=if (Test-Path $source -PathType Container) {$source} else {Split-Path $source -Parent}
    $reviewed=@($authorization.inputs | ForEach-Object { [IO.Path]::GetFullPath($_.path) })
    if ($manifest.engine -eq 'ffmpeg') {
        $required=@($source)
        if ('segments' -in $manifest.PSObject.Properties.Name) { $required+=@($manifest.segments) }
        if ('audioPath' -in $manifest.PSObject.Properties.Name -and $manifest.audioPath) { $required+=$manifest.audioPath }
        foreach ($media in $required) {
            $mediaPath=Assert-RenderPath $media $project -MustExist
            if (-not (Test-Path $mediaPath -PathType Leaf) -or $mediaPath -notin $reviewed) { throw "Unreviewed media input: $mediaPath" }
        }
    } else {
        foreach ($directory in Get-ChildItem -LiteralPath $reviewRoot -Directory -Recurse -Force | Where-Object { $_.FullName -notmatch '[\\/](\.hyperframes|renders|exports|logs|reports)([\\/]|$)' }) {
            $null=Assert-RenderPath $directory.FullName $project -MustExist
        }
        foreach ($file in Get-ChildItem -LiteralPath $reviewRoot -File -Recurse -Force | Where-Object { $_.FullName -notmatch '[\\/](\.hyperframes|renders|exports|logs|reports)[\\/]' }) {
            $null=Assert-RenderPath $file.FullName $project -MustExist
            if ($file.FullName -notin $reviewed) { throw "Unreviewed source/asset: $($file.FullName)" }
        }
    }
    $inputText=(@($authorization.inputs | Sort-Object path | ForEach-Object { [IO.Path]::GetFullPath($_.path).ToLowerInvariant()+'|'+$_.sha256.ToUpperInvariant() }) -join "`n")
    $inputFingerprint=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($inputText)))
    return [pscustomobject]@{manifest=$manifest;manifestPath=$ManifestPath;authorization=$authorization;project=$project;source=$source;outputDirectory=$outputDirectory;output=$output;inputFingerprint=$inputFingerprint;nodePath=(Get-Command node.exe -CommandType Application).Source;hyperframesPath=[IO.Path]::GetFullPath((Join-Path $env:BYTES_STUDIO_HOME $configuration.tools.hyperframes.cliPath))}
}
