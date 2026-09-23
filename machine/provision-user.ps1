param(
    [string]$UserName = ""
)

$ErrorActionPreference = "Stop"

$sharedAgents   = "C:\ProgramData\opencode\AGENTS.md"
$sharedSkillSrc = "C:\ProgramData\opencode\unified-process"
$claudeImport   = "@C:/ProgramData/opencode/AGENTS.md"

$claudeContent = @"
$claudeImport

# Méthode globale (machine-wide — managed via C:\ProgramData\opencode\AGENTS.md)

Suis Unified Process AI (modes Rapide / Standard / Rigoureux, phases 01-04, gates, traçabilité).
Quand on te demande quel workflow tu suis, décris-le depuis AGENTS.md ci-dessus.
Applique-le sans le réciter : annonce juste le mode et la phase en une ligne au début de chaque tâche.
"@

if (-not (Test-Path -LiteralPath $sharedAgents)) {
    throw "Fichier partagé absent : $sharedAgents. Exécuter d'abord le déploiement machine-wide."
}

if ($UserName -eq "") {
    $homeDir = $env:USERPROFILE
} else {
    $homeDir = Join-Path "C:\Users" $UserName
    if (-not (Test-Path -LiteralPath $homeDir)) {
        throw "Home introuvable pour l'utilisateur '$UserName' : $homeDir"
    }
}

$targets = [ordered]@{
    "$homeDir\.codex\AGENTS.md"             = "copy"
    "$homeDir\.claude\CLAUDE.md"            = "claude"
    "$homeDir\.agents\skills\unified-process" = "skill"
}

foreach ($target in $targets.Keys) {
    $mode = $targets[$target]
    $parent = Split-Path -Parent $target
    $created = $false

    switch ($mode) {
        "copy" {
            if (Test-Path -LiteralPath $target) {
                $h1 = (Get-FileHash -LiteralPath $sharedAgents).Hash
                $h2 = (Get-FileHash -LiteralPath $target).Hash
                if ($h1 -eq $h2) {
                    Write-Output "OK   (déjà à jour) $target"
                    continue
                }
            }
            if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            Copy-Item -LiteralPath $sharedAgents -Destination $target -Force
            $created = $true
        }
        "claude" {
            if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            $existing = $(if (Test-Path -LiteralPath $target) { Get-Content -LiteralPath $target -Raw -Encoding UTF8 } else { "" })
            if ($existing.Trim() -ne $claudeContent.Trim()) {
                [System.IO.File]::WriteAllText($target, $claudeContent, (New-Object System.Text.UTF8Encoding($false)))
                $created = $true
            } else {
                Write-Output "OK   (déjà à jour) $target"
                continue
            }
        }
        "skill" {
            if (Test-Path -LiteralPath $target) {
                Write-Output "OK   (déjà présent) $target"
                continue
            }
            if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            Copy-Item -LiteralPath $sharedSkillSrc -Destination $target -Recurse -Force
            $created = $true
        }
    }

    if ($created) { Write-Output "CREATED $target" }
}

Write-Output "Provisioning terminé pour : $homeDir"