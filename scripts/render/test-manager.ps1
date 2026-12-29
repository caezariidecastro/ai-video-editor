#requires -Version 7.0
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$case=Join-Path $script:StudioRoot 'working/render-execution-diagnostics-20261229'
$results=[Collections.Generic.List[object]]::new()
function Expect-Rejection([string]$Name,[scriptblock]$Action,[string]$Pattern) {
    try { & $Action; throw 'Unexpected acceptance' }
    catch {
        if ($_.Exception.Message -notmatch $Pattern) { throw "$Name returned unexpected error: $($_.Exception.Message)" }
        $results.Add(@{name=$Name;status='pass';error=$_.Exception.Message})
    }
}
Expect-Rejection 'Sibling prefix escape' { Assert-RenderPath ($case+'-outside/file.mp4') $case } 'outside the permitted'
Expect-Rejection 'Parent traversal' { Assert-RenderPath "$case/../../outside.mp4" $case } 'outside the permitted'
Expect-Rejection 'UNC output' { Assert-RenderPath '\\server\share\output.mp4' $case } 'local absolute path'
Expect-Rejection 'Alternate data stream' { Assert-RenderPath "$case/file.mp4:hidden" $case } 'alternate data streams'
Expect-Rejection 'Authorization identifier traversal' { Get-RenderJob "$case/hyperframes-job.json" '../outside' } 'Invalid authorization identifier'
$baseline=Get-Content "$case/hyperframes-job.json" -Raw
$testPath=Join-Path $case 'invalid-test-job.json'
foreach ($mutation in @(
    @{name='Arbitrary command property';property='command';value='whoami';error='Unsupported manifest property'},
    @{name='Unknown operation';property='operation';value='shell';error='Unsupported rendering operation'},
    @{name='Boolean duration';property='duration';value=$true;error='Invalid duration'},
    @{name='String frame rate';property='frameRate';value='24';error='Invalid frame rate'},
    @{name='Output outside project';property='outputDirectory';value='C:\Windows';error='outside the permitted'},
    @{name='Unregistered manifest path';property='status';value='prepared';error='Authorization does not match'}
)) {
    $manifest=$baseline | ConvertFrom-Json
    $manifest | Add-Member -NotePropertyName $mutation.property -NotePropertyValue $mutation.value -Force
    Write-RenderJson $testPath $manifest
    Expect-Rejection $mutation.name { Get-RenderJob $testPath 'diagnostic-hyperframes-20261229' } $mutation.error
}
$null=Get-RenderJob "$case/hyperframes-job.json" 'diagnostic-hyperframes-20261229'
$results.Add(@{name='Unchanged reviewed manifest accepted';status='pass'})
Write-RenderJson "$case/manager-tests.json" @{time=(Get-Date -Format o);results=$results.ToArray();passed=$results.Count;renderProcessesStarted=0}
Write-Host "$($results.Count) manager checks passed; no renderer launched."
