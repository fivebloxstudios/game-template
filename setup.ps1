# FiveBlox Studios project setup. Safe to run again at any time.
# Windows only. Run with:
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/fivebloxstudios/game-template/main/setup.ps1 | iex"
# Menus and spinners come from gum (charmbracelet), installed below. Without it, plain prompts are used instead.
# Keep this file ASCII: Windows PowerShell reads saved scripts in the local code page.

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$Organization = 'fivebloxstudios'
$TemplateName = 'game-template'
$ProjectsFolder = Join-Path $HOME 'FiveBlox'

$Accent = '212'
$Check = [char]0x2713
$Cross = [char]0x2717
$Dot = [char]0x2022
$script:UseGum = $false

$OnePlaceSection = @'
## One place

Everyone works in the Team place (`TEAM_PLACE_ID`) through Team Create. Builders build there, and one coder's Rojo syncs the code into it. `MY_PLACE_ID` in `.env` is the Team place too, so `/fiveblox:start` opens it.

- Only one person connects Rojo at a time. Rojo replaces the folders it owns (`ReplicatedStorage.shared`, `ServerScriptService.server`, `StarterPlayerScripts.client` and the packages) for everyone in the session.
- Never build anything by hand inside those folders. Rojo deletes it.
- Builders see code changes as soon as they're saved, so keep the place playable: finish or undo a change before stepping away.

Code lives in git, under `src/`, including UI built in code. Everything else lives in the Team place.


'@

$OnePlaceRule = @'
## The one rule

**Everyone builds in the Team place, and only one person connects Rojo at a time.** Rojo replaces the code folders for everyone, so anything built by hand inside them is lost.
'@

# ---------- look and feel ----------

function Write-Banner {
	if ($script:UseGum) {
		& gum style --border rounded --border-foreground $Accent --padding '1 4' --margin '1 2' --bold 'FiveBlox Studios' 'Project setup' | Out-Host
	} else {
		Write-Host ''
		Write-Host '  FiveBlox Studios - Project setup' -ForegroundColor Magenta
		Write-Host ''
	}
}

function Write-Section {
	param([string]$Title)
	Write-Host ''
	if ($script:UseGum) {
		& gum style --foreground $Accent --bold --margin '0 2' $Title | Out-Host
	} else {
		Write-Host "  $Title" -ForegroundColor Magenta
	}
}

function Write-Done {
	param([string]$Text)
	Write-Host "  $Check " -ForegroundColor Green -NoNewline
	Write-Host $Text
}

function Write-Note {
	param([string[]]$Lines)
	if ($script:UseGum) {
		& gum style --border normal --border-foreground 240 --padding '0 2' --margin '0 2' --width 72 @Lines | Out-Host
	} else {
		foreach ($line in $Lines) { Write-Host "  | $line" -ForegroundColor DarkGray }
	}
}

function Read-Choice {
	param([string]$Header, [System.Collections.Specialized.OrderedDictionary]$Options)
	$labels = @($Options.Keys)
	if ($script:UseGum) {
		$picked = & gum choose --header $Header --cursor.foreground $Accent --header.foreground $Accent --padding '1 2' @labels
		if ($LASTEXITCODE -ne 0 -or -not $picked) { throw 'Setup was cancelled.' }
		return $Options[[string]$picked]
	}
	Write-Host ''
	Write-Host "  $Header"
	for ($index = 0; $index -lt $labels.Count; $index++) { Write-Host "    $($index + 1). $($labels[$index])" }
	while ($true) {
		$answer = Read-Host '  Type a number'
		if ($answer -match '^\d+$' -and [int]$answer -ge 1 -and [int]$answer -le $labels.Count) { return $Options[$labels[[int]$answer - 1]] }
	}
}

function Read-Text {
	param([string]$Header, [string]$Placeholder, [string]$Pattern, [string]$Hint)
	while ($true) {
		if ($script:UseGum) {
			$answer = & gum input --header $Header --placeholder $Placeholder --prompt '> ' --prompt.foreground $Accent --header.foreground $Accent --padding '1 2' --width 72
			if ($LASTEXITCODE -ne 0) { throw 'Setup was cancelled.' }
		} else {
			$answer = Read-Host "  $Header"
		}
		$answer = ([string]$answer).Trim()
		if ($answer -match $Pattern) { return $Matches[0] }
		Write-Host "  $Cross $Hint" -ForegroundColor Yellow
	}
}

# Runs a program behind a spinner, and shows its output only if it fails.
function Invoke-Step {
	param([string]$Title, [string]$Done, [string]$Command, [string[]]$Arguments, [switch]$Optional)
	# the exit code decides success; many tools print progress to stderr
	$ErrorActionPreference = 'Continue'
	if ($script:UseGum) {
		# gum draws the spinner on stderr, which stays on screen, and hands the command's output back on stdout
		$output = & gum spin --spinner dot --spinner.foreground $Accent --title " $Title" --show-output -- $Command @Arguments
	} else {
		Write-Host "  $Dot $Title"
		$output = & $Command @Arguments 2>&1
	}
	if ($LASTEXITCODE -ne 0) {
		Write-Host "  $Cross $Title" -ForegroundColor Red
		foreach ($line in $output) { Write-Host "    $line" -ForegroundColor DarkGray }
		if ($Optional) { return $false }
		throw "$Title failed."
	}
	Write-Done $Done
	return $true
}

# ---------- tools ----------

function Update-SessionPath {
	$machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
	$user = [Environment]::GetEnvironmentVariable('Path', 'User')
	$env:Path = "$machine;$user"
}

function Initialize-Gum {
	$ErrorActionPreference = 'Continue'
	if (-not (Get-Command gum -ErrorAction SilentlyContinue)) {
		Write-Host '  Getting the setup wizard ready...' -ForegroundColor DarkGray
		try {
			& winget install --id charmbracelet.gum --exact --source winget --silent --accept-package-agreements --accept-source-agreements *> $null
			Update-SessionPath
		} catch {}
	}
	$script:UseGum = [bool](Get-Command gum -ErrorAction SilentlyContinue)
}

function Install-Tool {
	param([string]$Command, [string]$PackageId, [string]$Name)
	if (Get-Command $Command -ErrorAction SilentlyContinue) {
		Write-Done "$Name is installed"
		return
	}
	[void](Invoke-Step "Installing $Name" "$Name installed" 'winget' @('install', '--id', $PackageId, '--exact', '--source', 'winget', '--accept-package-agreements', '--accept-source-agreements'))
	Update-SessionPath
}

function Add-MiseShimsToPath {
	$shims = Join-Path $env:LOCALAPPDATA 'mise\shims'
	$user = [Environment]::GetEnvironmentVariable('Path', 'User')
	if ($user -notlike "*$shims*") {
		[Environment]::SetEnvironmentVariable('Path', "$user;$shims", 'User')
	}
	if ($env:Path -notlike "*$shims*") { $env:Path = "$env:Path;$shims" }
}

function Connect-GitHub {
	# gh writes its status to stderr, which Windows PowerShell would treat as an error here
	$ErrorActionPreference = 'Continue'
	& gh auth status *> $null
	if ($LASTEXITCODE -ne 0) {
		Write-Note @('Log in with YOUR OWN GitHub account in the browser window that opens.')
		& gh auth login --web --git-protocol https --hostname github.com | Out-Host
		if ($LASTEXITCODE -ne 0) { throw 'GitHub login failed.' }
	}
	& gh auth setup-git | Out-Null
	Write-Done "Signed in to GitHub as $(& gh api user --jq '.login')"
}

# ---------- project files ----------

function Read-PlaceNumber {
	param([string]$Header)
	return Read-Text $Header 'Paste the number, or the page address that contains it' '\d{5,}' 'That should be a long number, like 1234567890.'
}

function Replace-InFile {
	param([string]$Path, [string]$Old, [string]$New)
	$text = [IO.File]::ReadAllText($Path)
	[IO.File]::WriteAllText($Path, $text.Replace($Old, $New))
}

function Replace-Section {
	param([string]$Path, [string]$Pattern, [string]$New)
	$text = [IO.File]::ReadAllText($Path)
	[IO.File]::WriteAllText($Path, [regex]::Replace($text, $Pattern, $New.Replace('$', '$$')))
}

function Get-MiseValue {
	param([string]$Path, [string]$Name)
	$match = [regex]::Match([IO.File]::ReadAllText((Join-Path $Path 'mise.toml')), "(?m)^$Name\s*=\s*`"([^`"]*)`"")
	return $match.Groups[1].Value
}

function Use-OnePlace {
	param([string]$Path)
	Replace-InFile (Join-Path $Path 'mise.toml') 'SINGLE_PLACE = "false"' 'SINGLE_PLACE = "true"'
	$claudeFile = Join-Path $Path 'CLAUDE.md'
	Replace-Section $claudeFile '(?s)## Two places, two jobs.*?(?=## Studio MCP rules)' $OnePlaceSection
	Replace-Section $claudeFile '(?s)## Getting new world work into a test place.*?(?=## Git)' ''
	Replace-Section (Join-Path $Path 'README.md') '(?s)## The one rule.*$' $OnePlaceRule
}

function Set-GitIdentity {
	param([string]$Path)
	$login = & gh api user --jq '.login'
	$id = & gh api user --jq '.id'
	$displayName = & gh api user --jq '.name // .login'
	& git -C $Path config user.name $displayName
	& git -C $Path config user.email "$id+$login@users.noreply.github.com"
}

# ---------- journeys ----------

function New-Game {
	param([switch]$Migrating)
	Write-Section ($(if ($Migrating) { 'Move a game onto this workflow' } else { 'Create a new game' }))

	$name = Read-Text 'Game folder name' 'lowercase with dashes, like box-for-eggs' '^[a-z0-9][a-z0-9-]*$' 'Use only lowercase letters, numbers and dashes.'

	$onePlace = $false
	if ($Migrating) {
		Write-Note @('Use your existing game. Nothing in it changes yet. Its start place becomes the Team place.')
	} else {
		$onePlace = (Read-Choice 'How will your team work?' ([ordered]@{
			'A test place per person   (several coders)' = $false
			'One place for everyone    (one coder, everyone else builds)' = $true
		}))
		Write-Note @('Create the experience first: publish a new place to the FiveBlox group and turn on Team Create.')
	}

	$universe = Read-PlaceNumber 'Universe ID   (Creator Hub > the experience > Overview, in the page address)'
	$teamPlace = Read-PlaceNumber 'Team place ID   (the start place of that experience)'

	$path = Join-Path $ProjectsFolder $name
	[void](Invoke-Step "Creating $Organization/$name on GitHub" "Created $Organization/$name" 'gh' @('repo', 'create', "$Organization/$name", '--private', '--template', "$Organization/$TemplateName"))

	# GitHub fills a repo from a template in the background, so the first clone can be too early
	for ($attempt = 1; $attempt -le 5; $attempt++) {
		Start-Sleep -Seconds 3
		if (Invoke-Step 'Downloading it' "Downloaded to $path" 'gh' @('repo', 'clone', "$Organization/$name", $path) -Optional) { break }
		if (Test-Path $path) { Remove-Item -Recurse -Force $path }
		if ($attempt -eq 5) { throw "Could not download $Organization/$name." }
	}

	foreach ($file in '.rogen.json', 'wally.toml', 'wally.lock', 'CLAUDE.md') {
		Replace-InFile (Join-Path $path $file) $TemplateName $name
	}
	$miseFile = Join-Path $path 'mise.toml'
	Replace-InFile $miseFile 'UNIVERSE_ID = "0"' "UNIVERSE_ID = `"$universe`""
	Replace-InFile $miseFile 'TEAM_PLACE_ID = "0"' "TEAM_PLACE_ID = `"$teamPlace`""
	if ($onePlace) { Use-OnePlace $path }

	Set-GitIdentity $path
	& git -C $path add -A
	& git -C $path commit -q -m 'project setup'
	[void](Invoke-Step 'Saving the project setup' 'Project set up on GitHub' 'git' @('-C', $path, 'push', '-q'))
	return $path
}

function Join-Game {
	Write-Section 'Join a game'
	$games = @(& gh repo list $Organization --limit 200 --json name --jq '.[].name' | Where-Object { $_ -ne $TemplateName } | Sort-Object)
	if ($games.Count -eq 0) { throw "No games found in $Organization. Has someone added you to the organization?" }

	$options = [ordered]@{}
	foreach ($game in $games) { $options[$game] = $game }
	$name = Read-Choice 'Which game?' $options

	$path = Join-Path $ProjectsFolder $name
	if (Test-Path (Join-Path $path '.git')) {
		[void](Invoke-Step "Updating $name" "$name is up to date" 'git' @('-C', $path, 'pull', '--ff-only', '-q'))
	} else {
		[void](Invoke-Step "Downloading $name" "Downloaded to $path" 'gh' @('repo', 'clone', "$Organization/$name", $path))
	}
	return $path
}

function Register-TestPlace {
	param([string]$Path)
	$envFile = Join-Path $Path '.env'
	if (Test-Path $envFile) {
		Write-Done 'Your test place is already set'
		return
	}

	if ((Get-MiseValue $Path 'SINGLE_PLACE') -eq 'true') {
		[IO.File]::WriteAllText($envFile, "MY_PLACE_ID=$(Get-MiseValue $Path 'TEAM_PLACE_ID')`n")
		Write-Done 'One-place game: you work in the Team place'
		return
	}

	Write-Section 'Your test place'
	Write-Note @(
		'You need your own place to test code in. In Studio: open the game,',
		'View > Asset Manager > Places, Add New Place, and name it after yourself.',
		'Then right-click it and choose Copy ID.'
	)
	$place = Read-PlaceNumber 'Your test place ID'
	[IO.File]::WriteAllText($envFile, "MY_PLACE_ID=$place`n")
	Write-Done 'Test place saved'
}

function Install-ClaudePlugin {
	param([string]$Path)
	# the plugin lives in a private repo; fetch it over HTTPS with the GitHub login above, including later updates
	[Environment]::SetEnvironmentVariable('CLAUDE_CODE_PLUGIN_PREFER_HTTPS', '1', 'User')
	$env:CLAUDE_CODE_PLUGIN_PREFER_HTTPS = '1'

	if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
		Write-Done 'Claude Code installs the FiveBlox plugin the first time you open the game'
		return
	}

	Push-Location $Path
	try {
		$added = Invoke-Step 'Adding the FiveBlox plugins' 'FiveBlox plugins found' 'claude' @('plugin', 'marketplace', 'add', "$Organization/claude-plugins") -Optional
		$installed = $added -and (Invoke-Step 'Installing the FiveBlox plugin' 'FiveBlox plugin installed' 'claude' @('plugin', 'install', 'fiveblox@fiveblox', '--scope', 'local') -Optional)
		if (-not $installed) { Write-Done 'Claude Code installs the FiveBlox plugin the first time you open the game' }
	} finally {
		Pop-Location
	}
}

function Initialize-Project {
	param([string]$Path)
	Set-GitIdentity $Path
	Register-TestPlace $Path

	Write-Section 'Getting the project ready'
	Push-Location $Path
	try {
		[void](Invoke-Step 'Trusting the project tools' 'Project tools trusted' 'mise' @('trust', '--yes'))
		[void](Invoke-Step 'Installing Rojo, Wally and the code tools' 'Code tools installed' 'mise' @('install', '--yes'))
		[void](Invoke-Step 'Downloading packages' 'Packages downloaded' 'mise' @('run', 'types'))
		[void](Invoke-Step 'Adding the Rojo plugin to Studio' 'Rojo plugin added to Studio' 'mise' @('exec', '--', 'rojo', 'plugin', 'install'))
	} finally {
		Pop-Location
	}
	Install-ClaudePlugin $Path
}

function Write-Finish {
	param([string]$Path, [string]$Journey)
	$nextCommand = if ($Journey -eq 'migrate') { '/fiveblox:migrate' } else { '/fiveblox:start' }
	# a single space, because Windows PowerShell drops empty arguments
	$lines = @(
		'All set.',
		' ',
		"Your project is in $Path",
		' ',
		'Last steps, once per PC:',
		'  1. Restart Roblox Studio.',
		'  2. In Studio: Assistant > ... > Manage MCP Servers >',
		'     turn on Enable Studio as MCP server.',
		"  3. Open that folder in Claude Code and type $nextCommand"
	)
	Write-Host ''
	if ($script:UseGum) {
		& gum style --border rounded --border-foreground 42 --padding '1 3' --margin '0 2' @lines | Out-Host
	} else {
		foreach ($line in $lines) { Write-Host "  $line" -ForegroundColor Green }
	}
	Write-Host ''
}

# ---------- main ----------

try {
	Initialize-Gum
	Write-Banner

	Write-Section 'Checking this PC'
	Install-Tool 'git' 'Git.Git' 'git'
	Install-Tool 'gh' 'GitHub.cli' 'GitHub CLI'
	Install-Tool 'mise' 'jdx.mise' 'mise'
	Add-MiseShimsToPath
	Connect-GitHub
	New-Item -ItemType Directory -Force $ProjectsFolder | Out-Null

	$journey = Read-Choice 'What do you want to do?' ([ordered]@{
		'Join a game that already exists' = 'join'
		'Create a brand new game' = 'new'
		'Move a game we already have onto this workflow' = 'migrate'
	})
	$projectPath = switch ($journey) {
		'new' { New-Game }
		'migrate' { New-Game -Migrating }
		default { Join-Game }
	}
	Initialize-Project $projectPath
	Write-Finish $projectPath $journey
} catch {
	Write-Host ''
	Write-Host "  $Cross $($_.Exception.Message)" -ForegroundColor Red
	Write-Host '  Nothing is lost. Fix that, then run the same command again.' -ForegroundColor DarkGray
	Write-Host ''
}
