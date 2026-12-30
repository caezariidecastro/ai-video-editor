#requires -Version 7.0
[CmdletBinding()]param([Alias('DryRun')][switch]$CheckOnly)
. "$PSScriptRoot/lib/common.ps1"
$actions=[Collections.Generic.List[string]]::new()
foreach ($dir in 'scripts/setup/lib','reports/phase-2/blender','reports/phase-2/ffmpeg','reports/phase-2/hyperframes','logs/setup','cache/downloads','tools/blender') {
    if (-not (Test-Path "$script:Root/$dir")) { if (-not $CheckOnly) { New-Item -ItemType Directory "$script:Root/$dir" | Out-Null };$actions.Add("directory: $dir") }
}
Test-Case 'Phase 1 prerequisite installations' {
    foreach ($file in $script:Node,$script:NpmCli,$script:HfCli,$env:HYPERFRAMES_FFMPEG_PATH,$env:HYPERFRAMES_FFPROBE_PATH) { Assert-True (Test-Path $file) "Missing preserved prerequisite: $file; no automatic replacement permitted" }
    'Reused; no upgrades'
}
Test-Case 'FFmpeg and FFprobe identities' {
    Assert-True ((Get-FileHash $env:HYPERFRAMES_FFMPEG_PATH).Hash -eq $script:Config.tools.ffmpeg.ffmpegSha256) 'FFmpeg SHA256 mismatch'
    Assert-True ((Get-FileHash $env:HYPERFRAMES_FFPROBE_PATH).Hash -eq $script:Config.tools.ffmpeg.ffprobeSha256) 'FFprobe SHA256 mismatch'
    'Verified Phase 1 SHA256 hashes'
}
Test-Case 'Blender official archive and portable identity' {
    $zip="$script:Root/cache/downloads/blender-4.5.18-windows-x64.zip"
    $manifest="$script:Root/cache/downloads/blender-4.5.18.sha256"
    $base='https://download.blender.org/release/Blender4.5/'
    if (-not (Test-Path $manifest)) {
        if ($CheckOnly) { throw 'Manifest absent; apply required' }
        Invoke-WebRequest ($base+'blender-4.5.18.sha256') -OutFile $manifest
    }
    $line=@(Get-Content $manifest | Where-Object { $_ -match '^[a-fA-F0-9]{64}\s+\*?blender-4\.5\.18-windows-x64\.zip$' })
    Assert-True ($line.Count -eq 1) 'Exact archive missing from checksum manifest'
    $expected=($line[0] -split '\s+')[0].ToLowerInvariant()
    Assert-True ($expected -eq 'a30713554b8fe83e92114d7792a75cbc5204333b6edd886852c82195572a6c34') 'Vendor checksum differs from reviewed Phase 2 checksum'
    if (-not (Test-Path $zip)) {
        if ($CheckOnly) { throw 'Archive absent; apply required' }
        Invoke-WebRequest ($base+'blender-4.5.18-windows-x64.zip') -OutFile "$zip.partial"
        Assert-True ((Get-FileHash "$zip.partial").Hash -eq $expected) 'Downloaded ZIP hash mismatch; left partial for investigation'
        Move-Item -LiteralPath "$zip.partial" -Destination $zip
        $actions.Add('downloaded verified Blender ZIP')
    }
    Assert-True ((Get-FileHash $zip).Hash -eq $expected) 'Blender ZIP SHA256 mismatch'
    if (-not (Test-Path $env:BLENDER_PATH)) {
        if ($CheckOnly) { throw 'Blender absent; apply required' }
        Assert-True (-not (Test-Path (Split-Path $env:BLENDER_PATH))) 'Partial destination exists; refusing overwrite'
        Expand-Archive -LiteralPath $zip -DestinationPath "$script:Root/tools/blender"
        $actions.Add('extracted Blender portable')
    }
    # Match the existing executable to the verified ZIP before executing it.
    $archive=[IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $entry=$archive.GetEntry('blender-4.5.18-windows-x64/blender.exe')
        Assert-True ($null -ne $entry) 'ZIP executable entry missing'
        $stream=$entry.Open();try { $sha=[Security.Cryptography.SHA256]::Create();try{$binaryHash=[Convert]::ToHexString($sha.ComputeHash($stream))}finally{$sha.Dispose()} }finally{$stream.Dispose()}
        Assert-True ((Get-FileHash $env:BLENDER_PATH).Hash -eq $binaryHash) 'Installed Blender executable differs from verified archive'
    } finally { $archive.Dispose() }
    $v=Invoke-Tool 'blender-version' $env:BLENDER_PATH @('--version')
    Assert-True ($v.stdout -match '(?m)^Blender 4\.5\.18 LTS') 'Blender version mismatch'
    [ordered]@{version='4.5.18';url=$base+'blender-4.5.18-windows-x64.zip';expectedSha256=$expected;actualSha256=(Get-FileHash $zip).Hash;executableSha256=$binaryHash;method='reused verified portable ZIP installation'}
}
Test-Case 'Playwright exact project-local dependency' {
    $pkg=Get-Content "$script:Root/package.json" -Raw | ConvertFrom-Json
    $installed="$script:Root/node_modules/@playwright/cli/package.json"
    if (-not (Test-Path $installed)) {
        if ($CheckOnly) { throw 'Playwright absent; apply required' }
        $meta=Invoke-RestMethod 'https://registry.npmjs.org/@playwright%2fcli/0.1.27'
        $meta | ConvertTo-Json -Depth 30 | Set-Content "$script:ReportRoot/playwright-registry-metadata.json"
        Invoke-WebRequest 'https://raw.githubusercontent.com/microsoft/playwright-cli/v0.1.27/package.json' -OutFile "$script:ReportRoot/playwright-official-package.json"
        $p=Invoke-Tool 'playwright-install' (Get-Process -Id $PID).Path @('-NoProfile','-File',"$PSScriptRoot/install-playwright-phase2.ps1")
        $actions.Add('installed exact project-local Playwright CLI')
        $pkg=Get-Content "$script:Root/package.json" -Raw | ConvertFrom-Json
    }
    Assert-True ($pkg.devDependencies.'@playwright/cli' -eq '0.1.27') 'Playwright project pin mismatch'
    $local=Get-Content $installed -Raw | ConvertFrom-Json
    Assert-True ($local.version -eq '0.1.27') 'Playwright installed version mismatch'
    $lock=Get-Content "$script:Root/package-lock.json" -Raw | ConvertFrom-Json -AsHashtable
    Assert-True ($lock.packages['node_modules/@playwright/cli'].integrity -eq 'sha512-DME+yOl1kdojXje+0sOSUUNaH+/tcRD2mfOCpvS1S0vgRf+UMuq4u8phMCUUNLcfEk/S1e+Ho47S8y4OUgFm5Q==') 'Playwright integrity mismatch'
    Assert-True (Test-Path "$script:Root/node_modules/.bin/playwright-cli.cmd") 'Local executable shim missing'
    (Invoke-Tool 'playwright-version' $script:Node @($script:PwCli,'--version')).stdout.Trim()
}
Test-Case 'HyperFrames pin preservation' {
    $pkg=Get-Content "$script:Root/package.json" -Raw | ConvertFrom-Json
    $lock=Get-Content "$script:Root/package-lock.json" -Raw | ConvertFrom-Json -AsHashtable
    Assert-True ($pkg.devDependencies.hyperframes -eq '0.10.81' -and $lock.packages['node_modules/hyperframes'].version -eq '0.10.81') 'HyperFrames pin changed'
    (Invoke-Tool 'hyperframes-version' $script:Node @($script:HfCli,'--version')).stdout.Trim()
}
Test-Case 'Activation idempotency' {
    . "$script:Root/activate.ps1" -Quiet -NoLocation
    $first=$env:PATH
    . "$script:Root/activate.ps1" -Quiet -NoLocation
    Assert-True ($first -ceq $env:PATH) 'Repeated activation changed PATH'
    foreach ($name in 'BYTES_STUDIO_HOME','BYTES_STUDIO_SHARED','BLENDER_PATH','HYPERFRAMES_FFMPEG_PATH','HYPERFRAMES_FFPROBE_PATH') { Assert-True ([bool][Environment]::GetEnvironmentVariable($name)) "Missing $name" }
    'Stable PATH and process environment'
}
exit (Save-Report 'install' @{checkOnly=[bool]$CheckOnly;actions=@($actions.ToArray());packageLockSha256=(Get-FileHash "$script:Root/package-lock.json").Hash})
