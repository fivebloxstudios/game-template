# Runs the Jest specs in tests/ inside a real Roblox server.
# Builds the place with the tests and Jest added, saves it as a new version of the CI place through Open Cloud,
# runs scripts/run-tests.luau against that version, prints the logs and fails when a test fails.
# Needs ROBLOX_API_KEY, ROBLOX_CI_UNIVERSE_ID and ROBLOX_CI_PLACE_ID (GitHub secrets and variables in CI). See docs/CI.md.
# Works in Windows PowerShell 5.1 and in pwsh on the Linux CI runner.

$ErrorActionPreference = 'Stop'

$apiKey = $env:ROBLOX_API_KEY
$universeId = $env:ROBLOX_CI_UNIVERSE_ID
$placeId = $env:ROBLOX_CI_PLACE_ID
if (-not $apiKey -or -not ($universeId -match '^\d+$') -or -not ($placeId -match '^\d+$')) {
	throw 'Engine tests need ROBLOX_API_KEY, ROBLOX_CI_UNIVERSE_ID and ROBLOX_CI_PLACE_ID. See docs/CI.md.'
}

$headers = @{ 'x-api-key' = $apiKey }
$curl = if ($IsLinux -or $IsMacOS) { 'curl' } else { 'curl.exe' } # in Windows PowerShell, plain curl is Invoke-WebRequest

# the game's project plus the specs and Jest, which never ship in the real game
$project = Get-Content default.project.json -Raw | ConvertFrom-Json
$project.tree.ReplicatedStorage | Add-Member -NotePropertyName DevPackages -NotePropertyValue @{ '$path' = 'DevPackages' } -Force
$project.tree.ServerScriptService | Add-Member -NotePropertyName tests -NotePropertyValue @{ '$path' = 'tests' } -Force
[IO.File]::WriteAllText((Join-Path $PWD 'test.project.json'), ($project | ConvertTo-Json -Depth 100))
& rojo build test.project.json --output test.rbxl
if ($LASTEXITCODE -ne 0) { throw 'rojo build failed.' }

Write-Host 'Saving the test build to the CI place...'
$request = @{ assetId = [long]$placeId; assetType = 'Place'; published = $false } | ConvertTo-Json -Compress
$upload = & $curl -sS --fail-with-body -X PATCH "https://apis.roblox.com/assets/v1/assets/$placeId" `
	-H "x-api-key: $apiKey" `
	--form-string "request=$request" `
	-F 'fileContent=@test.rbxl;type=application/octet-stream'
if ($LASTEXITCODE -ne 0) { throw "Saving the CI place failed: $upload" }
$operationPath = ($upload | ConvertFrom-Json).path

$versionNumber = $null
for ($attempt = 0; $attempt -lt 60 -and -not $versionNumber; $attempt++) {
	Start-Sleep -Seconds 2
	$operation = Invoke-RestMethod -Headers $headers -Uri "https://apis.roblox.com/assets/v1/$operationPath"
	if (-not $operation.done) { continue }
	if ($operation.error) { throw "Saving the CI place failed: $($operation.error | ConvertTo-Json -Compress)" }
	$versionNumber = $operation.response.revisionId
}
if (-not $versionNumber) { throw 'Saving the CI place timed out.' }

Write-Host "Running tests on CI place version $versionNumber..."
$body = @{ script = (Get-Content scripts/run-tests.luau -Raw); timeout = '300s' } | ConvertTo-Json
$task = Invoke-RestMethod -Method Post -Headers $headers -ContentType 'application/json' -Body $body `
	-Uri "https://apis.roblox.com/cloud/v2/universes/$universeId/places/$placeId/versions/$versionNumber/luau-execution-session-tasks"

# the run itself is capped at 5 minutes, so stop waiting a little after that
for ($attempt = 0; $attempt -lt 110 -and $task.state -notin 'COMPLETE', 'FAILED', 'CANCELLED'; $attempt++) {
	Start-Sleep -Seconds 3
	$task = Invoke-RestMethod -Headers $headers -Uri "https://apis.roblox.com/cloud/v2/$($task.path)"
}

$logs = Invoke-RestMethod -Headers $headers -Uri "https://apis.roblox.com/cloud/v2/$($task.path)/logs?maxPageSize=10000"
foreach ($entry in $logs.luauExecutionSessionTaskLogs) {
	foreach ($message in $entry.messages) { Write-Host $message }
}

if ($task.state -ne 'COMPLETE') {
	throw "The test run ended as $($task.state): $($task.error.code) $($task.error.message)"
}

$summary = $task.output.results[0]
Write-Host "$($summary.passed) passed, $($summary.failed) failed, $($summary.total) total"
if (-not $summary.success) { exit 1 }
