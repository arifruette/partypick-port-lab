# Watch the source PR and the corresponding port branch in the lab repository.
param(
    [ValidateRange(1,2147483647)][int]$SourcePr=1,
    [ValidateRange(1,60)][int]$Minutes=10,
    [switch]$InjectFault,
    [switch]$Once,
    [switch]$Continuous
)
if ($Once -and $Continuous) {throw 'Choose -Once or -Continuous'}
. "$PSScriptRoot/api.ps1"
$branch=Get-LabPortBranch $SourcePr
$branchRef="refs/heads/$branch"
$deadline=[DateTime]::UtcNow.AddMinutes($Minutes)
Write-Host "Watching source PR #$SourcePr and $branch"
do {
    $src=Invoke-LabApi "pulls/$SourcePr"
    if ($src.state -eq 'closed' -and !$src.merged) {Write-Host 'Source PR closed without merging'; break}
    if ($src.merged) {
        $refs=Invoke-LabApi "git/matching-refs/heads/$branch"
        $tip=($refs | Where-Object ref -ceq $branchRef).object.sha
        $ports=@(Invoke-LabApi "pulls?state=all&head=${owner}:$branch&base=develop")
        if ($ports.Count -gt 1) {throw 'Unexpected duplicate port PRs'}
        if ($ports.Count -eq 1 -and $ports[0].state -eq 'closed') {Write-Host 'Port closed'; break}
        if (!$tip -or $tip -eq $src.merge_commit_sha) {
            & "$PSScriptRoot/worker.ps1" -SourcePr $SourcePr -Mode start -InjectFault:$InjectFault
        } elseif ($ports.Count -eq 1 -and $ports[0].head.sha -eq $tip) {
            $checks=(Invoke-LabApi "actions/workflows/ci.yml/runs?event=push&head_sha=$tip").workflow_runs
            $ci=$checks | Select-Object -First 1
            $reviews=Invoke-LabApi "pulls/$($ports[0].number)/reviews"
            $pending=$reviews | Where-Object { $_.user.login -eq $owner -and $_.commit_id -eq $tip -and $_.state -eq 'CHANGES_REQUESTED' }
            if ($ci.conclusion -eq 'failure') {
                & "$PSScriptRoot/worker.ps1" -SourcePr $SourcePr -Mode repair
            } elseif ($ci.conclusion -eq 'success' -and $pending) {
                & "$PSScriptRoot/worker.ps1" -SourcePr $SourcePr -Mode review
            } else {Write-Host "$tip · $($ci.conclusion) · no actionable feedback for this revision"}
        }
    }
    if ($Once) {break}
    Start-Sleep 15
} while ($Continuous -or [DateTime]::UtcNow -lt $deadline)
