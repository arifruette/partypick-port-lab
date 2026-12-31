function Read-LabArtifact($run, [string]$key) {
    if ($run.repository.full_name -ne $slug -or $run.head_repository.full_name -ne $slug -or $run.status -ne 'completed') {throw 'Unexpected run'}
    $artifact = (Invoke-LabApi "actions/runs/$($run.id)/artifacts").artifacts | Where-Object name -eq $key | Select-Object -First 1
    if (!$artifact -or $artifact.expired -or $artifact.size_in_bytes -gt 100000) {throw "Missing or unexpected $key artifact; inspect $($run.html_url)"}
    $zipResponse = Invoke-WebRequest -Headers $headers -Uri "https://api.github.com/repos/$slug/actions/artifacts/$($artifact.id)/zip" -TimeoutSec 35
    $stream=[IO.MemoryStream]::new([byte[]]$zipResponse.Content)
    $zip=[IO.Compression.ZipArchive]::new($stream)
    try {
        $entry=$zip.GetEntry("$key.json")
        if (!$entry -or $entry.Length -gt 64000) {throw 'Bad feedback size or name'}
        $reader=[IO.StreamReader]::new($entry.Open())
        try {$raw=$reader.ReadToEnd()} finally {$reader.Dispose()}
        $obj=$raw | ConvertFrom-Json
        $raw | Set-Content -LiteralPath (Join-Path $cache "$key-$($run.id).json") -Encoding utf8
        return $obj
    } finally { $zip.Dispose(); $stream.Dispose() }
}
function Wait-LabRun([string]$workflow,[string]$event,[string]$sha) {
    for ($i=0;$i -lt 40;$i++) {
        $query="event=$event&per_page=20"
        if ($sha) {$query+="&head_sha=$sha"}
        $runs=(Invoke-LabApi "actions/workflows/$workflow.yml/runs?$query").workflow_runs
        $r = $runs | Where-Object { !$sha -or $_.head_sha -eq $sha } | Select-Object -First 1
        if ($r -and $r.status -eq 'completed') {Write-Host "$($r.html_url) $($r.conclusion)"; return $r}
        Start-Sleep 5
    }
    throw "Timeout for $workflow $sha"
}
