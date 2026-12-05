# Fetches every ready-made workout from the Elevon app's Firestore and writes _build\workouts.json.
# Run:  powershell -ExecutionPolicy Bypass -File _build\import-firestore.ps1
# Then: powershell -ExecutionPolicy Bypass -File _build\build.ps1
# Categories come from _build\categories.json; a new workout that is not listed there goes to "More workouts".
$ErrorActionPreference = 'Stop'
$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8 = New-Object Text.UTF8Encoding $false
$url  = 'https://firestore.googleapis.com/v1/projects/gym-app-es1o0y/databases/(default)/documents/users/S2uXoEPlmj6Eugfb8bqP'

$wc = New-Object Net.WebClient
$wc.Encoding = [Text.Encoding]::UTF8
$doc = $wc.DownloadString($url) | ConvertFrom-Json
$progs = @($doc.fields.mainList.arrayValue.values | ForEach-Object { $_.mapValue.fields })

$catOf = @{}
$cats = [IO.File]::ReadAllText("$dir\categories.json", [Text.Encoding]::UTF8) | ConvertFrom-Json
$order = @($cats.PSObject.Properties.Name)
foreach ($c in $order) { foreach ($n in $cats.$c) { $catOf[$n.ToLower()] = $c } }

function Sets($detail) {
  $first = (([string]$detail) -split "`n")[0] -replace '^\s*✧\s*', ''
  $first.Trim()
}

$out = New-Object Collections.ArrayList
$seen = @{}
$i = 0
foreach ($p in $progs) {
  $name = ([string]$p.name.stringValue).Trim()
  if (-not $name -or $seen.ContainsKey($name.ToLower())) { continue }
  $seen[$name.ToLower()] = 1
  $i++
  $days = New-Object Collections.ArrayList
  $d = 0
  foreach ($day in @($p.dayList.arrayValue.values)) {
    $d++
    $f = $day.mapValue.fields
    $ex = @(@($f.exerciseList.arrayValue.values) | Where-Object { $_ } | ForEach-Object {
      [ordered]@{ n = ([string]$_.mapValue.fields.name.stringValue).Trim(); s = (Sets $_.mapValue.fields.exerciseDetail.stringValue) }
    } | Where-Object { $_.n })
    $kcal = 0; [void][int]::TryParse([string]$f.calories.stringValue, [ref]$kcal)
    [void]$days.Add([ordered]@{ day = $d; kcal = $kcal; ex = $ex })
  }
  $cat = $catOf[$name.ToLower()]; if (-not $cat) { $cat = 'More workouts' }
  $img = [string]$p.mainImage.stringValue; if (-not $img) { $img = [string]$p.secImage.stringValue }
  [void]$out.Add([ordered]@{ id = $i; name = $name; level = [string]$p.level.stringValue; weeks = [string]$p.week.stringValue; cat = $cat; img = $img; days = @($days) })
}

# Order by category (as in categories.json), keeping the app's order inside each category.
$sorted = @()
foreach ($c in ($order + 'More workouts')) { $sorted += @($out | Where-Object { $_.cat -eq $c }) }
$json = ConvertTo-Json -InputObject $sorted -Depth 10 -Compress
[IO.File]::WriteAllText("$dir\workouts.json", $json, $utf8)
$more = @($out | Where-Object { $_.cat -eq 'More workouts' } | ForEach-Object { $_.name })
"workouts.json: $($sorted.Count) workouts"
if ($more.Count) { "Not in categories.json (shown under 'More workouts'): " + ($more -join ', ') }
