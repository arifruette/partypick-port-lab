# Bounded, foreground watcher for the single lab source PR. No service is installed.
param([ValidateRange(1,60)][int]$Minutes=10,[switch]$InjectFault,[switch]$Once)
. "$PSScriptRoot/api.ps1"
$deadline=[DateTime]::UtcNow.AddMinutes($Minutes)
do {
    $src=Invoke-LabApi 'pulls/1'
    if ($src.merged) {
        $refs=Invoke-LabApi 'git/matching-refs/heads/port/PP-42-ios'
        $tip=($refs | Where-Object ref -eq 'refs/heads/port/PP-42-ios').object.sha
        $ports=Invoke-LabApi "pulls?state=all&head=${owner}:port/PP-42-ios"
        if ($ports.Count -and $ports[0].state -eq 'closed') {Write-Host 'Port closed'; break}
        if (!$tip -or $tip -eq $src.merge_commit_sha) {
            & "$PSScriptRoot/worker.ps1" -Mode start -InjectFault:$InjectFault
        } elseif ($ports.Count -eq 1 -and $ports[0].head.sha -eq $tip) {
            $checks=(Invoke-LabApi "actions/workflows/ci.yml/runs?event=push&head_sha=$tip").workflow_runs
            $ci=$checks | Select-Object -First 1
            $reviews=Invoke-LabApi "pulls/$($ports[0].number)/reviews"
            $pending=$reviews | Where-Object { $_.user.login -eq $owner -and $_.commit_id -eq $tip -and $_.state -eq 'CHANGES_REQUESTED' }
            if ($ci.conclusion -eq 'failure') {
                & "$PSScriptRoot/worker.ps1" -Mode repair
            } elseif ($ci.conclusion -eq 'success' -and $pending) {
                & "$PSScriptRoot/worker.ps1" -Mode review
            } else {Write-Host "$tip · $($ci.conclusion) · no actionable feedback for this revision"}
        }
    }
    if ($Once) {break}
    Start-Sleep 15
} while ([DateTime]::UtcNow -lt $deadline)
