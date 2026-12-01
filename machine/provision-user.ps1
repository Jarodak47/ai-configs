param(
    [string]$UserName = ""
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$sharedAgents   = "C:\ProgramData\opencode\AGENTS.md"
$sharedAgentsRef = "C:/ProgramData/opencode/AGENTS.md"
$sharedSkillSrc = "C:\ProgramData\opencode\unified-process"
$claudeTemplate = Join-Path $scriptDir "templates\claude-entry.md"
$codexTemplate  = Join-Path $scriptDir "templates\codex-entry.md"

if (-not (Test-Path -LiteralPath $sharedAgents)) {
    throw "Shared AGENTS.md missing: $sharedAgents. Run machine-wide deployment first."
}
foreach ($tpl in @($claudeTemplate, $codexTemplate)) {
    if (-not (Test-Path -LiteralPath $tpl)) {
        throw "Template missing: $tpl"
    }
}

if ($UserName -eq "") {
    $homeDir = $env:USERPROFILE
} else {
    $homeDir = Join-Path "C:\Users" $UserName
    if (-not (Test-Path -LiteralPath $homeDir)) {
        throw "Home not found for user '$UserName': $homeDir"
    }
}

$utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Utf8([string]$path) {
    return [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
}

function Write-Utf8([string]$path, [string]$content) {
    [System.IO.File]::WriteAllText($path, $content, $utf8)
}

$claudeContent = (Read-Utf8 $claudeTemplate).Replace("{{SHARED_AGENTS}}", $sharedAgentsRef)

$codexHeader  = (Read-Utf8 $codexTemplate).Replace("{{SHARED_AGENTS}}", $sharedAgentsRef)
$methodology  = Read-Utf8 $sharedAgents
$codexContent = $codexHeader.TrimEnd() + "`n`n" + $methodology.TrimEnd() + "`n"

$targets = [ordered]@{}
$targets["$homeDir\.codex\AGENTS.md"]  = $codexContent
$targets["$homeDir\.claude\CLAUDE.md"] = $claudeContent

foreach ($target in $targets.Keys) {
    $content = $targets[$target]
    $parent  = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $existing = if (Test-Path -LiteralPath $target) { Read-Utf8 $target } else { "" }
    if ($existing.TrimEnd() -ne $content.TrimEnd()) {
        Write-Utf8 $target $content
        Write-Output "CREATED $target"
    } else {
        Write-Output "OK   (already up to date) $target"
    }
}

$skillTarget = "$homeDir\.agents\skills\unified-process"
if (-not (Test-Path -LiteralPath $skillTarget)) {
    if (-not (Test-Path -LiteralPath $sharedSkillSrc)) {
        throw "Shared skill missing: $sharedSkillSrc"
    }
    $parent = Split-Path -Parent $skillTarget
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    Copy-Item -LiteralPath $sharedSkillSrc -Destination $skillTarget -Recurse -Force
    Write-Output "CREATED $skillTarget"
} else {
    Write-Output "OK   (already present) $skillTarget"
}

Write-Output "Provisioning done for: $homeDir"