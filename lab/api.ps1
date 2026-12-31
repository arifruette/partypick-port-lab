$ErrorActionPreference='Stop'
$env:GCM_INTERACTIVE='never'
$owner='arifruette'
$name='partypick-port-lab'
$slug="$owner/$name"
$cache=Join-Path $PSScriptRoot '.runs'
$null=New-Item -ItemType Directory -Force -Path $cache
$script:credential = ("protocol=https`nhost=github.com`nusername=$owner`n`n" | git credential fill | ConvertFrom-StringData)
if (!$script:credential.password) {throw 'No GitHub credentials'}
$headers=@{Authorization="Bearer $($script:credential.password)";Accept='application/vnd.github+json'}
function Invoke-LabApi([string]$path,[string]$method='GET',$data=$null) {
  $url=if($path.StartsWith('/')){"https://api.github.com$path"}else{"https://api.github.com/repos/$slug/$path"}
  $argsApi=@{Uri=$url; Headers=$headers; Method=$method; ContentType='application/json'; TimeoutSec=35}
  if ($null -ne $data) { $argsApi.Body=($data|ConvertTo-Json -Depth 15 -Compress) }
  Invoke-RestMethod @argsApi
}
if ((Invoke-LabApi '/user').login -cne $owner) {throw 'Incorrect user'}

function Get-LabPortBranch([int]$number) {
  if ($number -eq 1) {return 'port/PP-42-ios'}
  return "port/PP-42-ios-pr-$number"
}
