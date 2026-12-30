#requires -Version 7.0
[CmdletBinding()]param([string[]]$RepositoriesToFetch=@('openai/skills','microsoft/playwright-cli','greensock/gsap-skills','cloudai-x/threejs-skills','kajisho5/blender-skill','kajisho5/ffmpeg-skill','iamaanahmad/agents-video-editing-skills','arjun988/blender-skills','EL4CTEO/blender-skills'))
$ErrorActionPreference='Stop'
$studio=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record="$studio/reports/skills-install/20261229"
New-Item -ItemType Directory -Force $record,"$studio/cache/downloads/skills-research" | Out-Null
if(-not(Test-Path "$record/initial-skill-hashes.json")){
    @(Get-ChildItem "$studio/.agents/skills" -Recurse -File | Get-FileHash | Select-Object Path,Hash) | ConvertTo-Json -Depth 4 | Set-Content "$record/initial-skill-hashes.json"
    @(Get-FileHash "$studio/package.json","$studio/package-lock.json","$studio/activate.ps1","$studio/config/workstation.json","$studio/config/storage.json" | Select-Object Path,Hash) | ConvertTo-Json -Depth 4 | Set-Content "$record/protected-file-hashes.json"
    & 'C:/Program Files/Git/cmd/git.exe' -C $studio status --porcelain=v1 | Set-Content "$record/initial-git-status.txt"
}
$repositories=$RepositoriesToFetch
if($repositories.Count -eq 1 -and $repositories[0].Contains(',')){$repositories=$repositories[0].Split(',')}
$results=foreach($repository in $repositories){
    try{
        $name=$repository.Replace('/','--')
        $metadata=Invoke-RestMethod "https://api.github.com/repos/$repository" -Headers @{'User-Agent'='BytesStudio-Skill-Research'} -TimeoutSec 40
        $commit=Invoke-RestMethod "https://api.github.com/repos/$repository/commits/$($metadata.default_branch)" -Headers @{'User-Agent'='BytesStudio-Skill-Research'} -TimeoutSec 40
        $summary=[ordered]@{repository=$repository;url=$metadata.html_url;stars=$metadata.stargazers_count;forks=$metadata.forks_count;archived=$metadata.archived;sizeKiB=$metadata.size;license=$metadata.license.spdx_id;defaultBranch=$metadata.default_branch;commit=$commit.sha;commitDate=$commit.commit.committer.date;observedAt=Get-Date -Format o}
        $summary | ConvertTo-Json -Depth 8 | Set-Content "$record/$name-metadata.json"
        Write-Host "$repository stars=$($summary.stars) license=$($summary.license) sizeKiB=$($summary.sizeKiB) commit=$($summary.commit)"
        if($metadata.size -le 150000){
            $zip="$studio/cache/downloads/skills-research/$name-$($commit.sha).zip"
            if(-not(Test-Path $zip)){Invoke-WebRequest "https://codeload.github.com/$repository/zip/$($commit.sha)" -OutFile $zip -TimeoutSec 180}
            $summary.archive=$zip;$summary.archiveSha256=(Get-FileHash $zip).Hash
            $archive=[IO.Compression.ZipFile]::OpenRead($zip)
            try{
                $entries=@($archive.Entries | Where-Object { $_.FullName -match '(^|/)SKILL\.md$' } | Select-Object FullName,Length)
                $entries | ConvertTo-Json -Depth 6 | Set-Content "$record/$name-skills.json"
                Write-Host "  Skill files: $($entries.Count)"
            }finally{$archive.Dispose()}
        }else{$summary.archive=$null;$summary.note='Large repository; use targeted source inspection'}
        $summary
    }catch{
        Write-Host "Research failed for $repository : $($_.Exception.Message)"
        [ordered]@{repository=$repository;error=$_.Exception.Message;observedAt=Get-Date -Format o}
    }
}
$previous=if(Test-Path "$record/repositories.json"){@(Get-Content "$record/repositories.json" -Raw | ConvertFrom-Json | Where-Object repository -NotIn $repositories)}else{@()}
@($previous)+@($results) | ConvertTo-Json -Depth 12 | Set-Content "$record/repositories.json"
