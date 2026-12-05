<#
.SYNOPSIS
  Schedules the daily word for a date (design/words/schedule.json).

.EXAMPLE
  powershell -File tools/set-word.ps1 2026-12-25 goldfish
  powershell -File tools/set-word.ps1 2026-12-24 drugas -AddSpecial "DRUGAS!!!"
  powershell -File tools/set-word.ps1 2026-12-25 -Remove
  powershell -File tools/set-word.ps1 -List

.NOTES
  The word must be 3-8 letters and a valid guess (in valid.txt or special.json),
  or she could never type the answer. -AddSpecial adds it to special.json with a
  celebration message. -Publish runs tools/deploy.sh afterwards: only once Dean
  has playtested and said go (studio rule).
#>
param(
  [string]$Date,
  [string]$Word,
  [string]$AddSpecial,
  [switch]$Remove,
  [switch]$List,
  [switch]$Publish
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$words = Join-Path $root 'design/words'
$schedulePath = Join-Path $words 'schedule.json'
$specialPath = Join-Path $words 'special.json'

function Read-Json($path) { Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json }
function Write-Json($obj, $path) {
  $text = $obj | ConvertTo-Json -Depth 10
  [IO.File]::WriteAllText($path, $text + "`n", (New-Object Text.UTF8Encoding $false))
}

$schedule = Read-Json $schedulePath

if ($List) {
  $schedule.days.PSObject.Properties | Sort-Object Name | ForEach-Object { "{0}  {1}" -f $_.Name, $_.Value }
  exit 0
}

if ($Date -notmatch '^\d{4}-\d{2}-\d{2}$') { throw "Date must look like 2026-12-25 (got '$Date')." }
[void][datetime]::ParseExact($Date, 'yyyy-MM-dd', $null)

if ($Remove) {
  $schedule.days.PSObject.Properties.Remove($Date)
  Write-Json $schedule $schedulePath
  "Removed $Date (it gets a random word from answers.txt)."
  exit 0
}

$Word = "$Word".Trim().ToLower()
if ($Word -notmatch '^[a-z]{3,8}$') { throw "Word must be 3-8 letters a-z (got '$Word')." }

$special = Read-Json $specialPath
$isSpecial = @($special.words | Where-Object { $_.word -eq $Word }).Count -gt 0
if ($AddSpecial -and -not $isSpecial) {
  $special.words += [pscustomobject]@{ word = $Word; theme = 'scheduled'; message = $AddSpecial }
  Write-Json $special $specialPath
  $isSpecial = $true
  "Added '$Word' to special.json with message: $AddSpecial"
}
$isValid = $isSpecial -or (Select-String -Path (Join-Path $words 'valid.txt') -Pattern "^$Word$" -Quiet)
if (-not $isValid) {
  throw "'$Word' isn't in valid.txt or special.json, so she couldn't guess it. Add -AddSpecial `"message`" to make it a special word."
}

$schedule.days | Add-Member -NotePropertyName $Date -NotePropertyValue $Word -Force
Write-Json $schedule $schedulePath
"Scheduled $Date -> $Word$(if ($isSpecial) { ' (special)' })"

if ($Publish) {
  "Publishing (tools/deploy.sh)..."
  Push-Location $root
  try { sh tools/deploy.sh } finally { Pop-Location }
} else {
  "Not published. When Dean says go: sh tools/deploy.sh (or rerun with -Publish)."
}
