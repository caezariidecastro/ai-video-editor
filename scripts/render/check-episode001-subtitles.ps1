#requires -Version 7.0
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$timeline=Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json
$directory=Join-Path $project 'recovery/subtitle-boundaries-v2'
if (Test-Path "$directory/results.json") { throw 'Subtitle QA output exists; inspect it instead of overwriting' }
New-Item -ItemType Directory -Force $directory | Out-Null
$frames=@(); $cues=@()
foreach ($line in $timeline.dialogue) {
    $samples=@()
    foreach ($point in @(@{kind='before';frame=[int][Math]::Ceiling($line.start*24)-1},@{kind='first';frame=[int][Math]::Ceiling($line.start*24)},@{kind='last';frame=[int][Math]::Ceiling($line.end*24)-1},@{kind='after';frame=[int][Math]::Ceiling($line.end*24)})) {
        $frame=[Math]::Max(0,$point.frame)
        $time=$frame/24.0
        $expected=@($timeline.dialogue|Where-Object {$time -ge $_.start -and $time -lt $_.end}).Count -gt 0
        $samples+=@{kind=$point.kind;frame=$frame;expected=$expected};$frames+=$frame
    }
    $cues+=@{id=$line.id;text=$line.text;samples=$samples}
}
$frames=@($frames|Sort-Object -Unique)
Write-RenderJson "$directory/plan.json" @{frames=$frames;cues=$cues}
$selection=($frames|ForEach-Object {"eq(n\,$_)"}) -join '+'
$null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-n','-i',"$project/exports/IT-Man-PH-EP001-Animatic-1080p-v2.mp4",'-vf',"select=$selection,scale=960:540",'-fps_mode','vfr',"$directory/boundary-%03d.png") $project "$directory/extract"
Invoke-RenderNative $script:NodePath @("$PSScriptRoot/subtitle-stats.cjs",$directory) $project "$directory/analysis"
