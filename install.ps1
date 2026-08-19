$ErrorActionPreference = "Stop"

$UserHome = [Environment]::GetFolderPath("UserProfile")
$CodexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $UserHome ".codex" }
$Version = (Get-Content -Raw -Path (Join-Path $PSScriptRoot "VERSION")).Trim()
$SkillSrc = Join-Path $PSScriptRoot "skill"
$AgentSrc = Join-Path $PSScriptRoot "agents"
$SkillDst = Join-Path $UserHome ".agents\skills\larkzee-forge"
$AgentDst = Join-Path $CodexHome "agents"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$BackupRoot = Join-Path $CodexHome "backups\larkzee-forge\$Timestamp"
$BackupUsed = $false

$NewAgentFiles = @(
    "larkzee_forge_frontend_recon.toml",
    "larkzee_forge_frontend_impl.toml",
    "larkzee_forge_backend_recon.toml",
    "larkzee_forge_backend_impl.toml"
)

$LegacyAgentFiles = @(
    "sol_luna_frontend_recon.toml",
    "sol_luna_frontend_impl.toml",
    "sol_luna_backend_recon.toml",
    "sol_luna_backend_impl.toml"
)

function Backup-Path {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$RelativeDestination
    )
    if (Test-Path $Source) {
        $Destination = Join-Path $BackupRoot $RelativeDestination
        $DestinationParent = Split-Path -Parent $Destination
        New-Item -ItemType Directory -Force -Path $DestinationParent | Out-Null
        Copy-Item -Path $Source -Destination $Destination -Recurse -Force
        $script:BackupUsed = $true
    }
}

function Test-LegacyNamespacedAgent {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path $Path -PathType Leaf)) { return $false }
    return (Get-Content -Raw -Path $Path).Contains("# Managed by sol-luna-dev-team")
}

function Test-LegacyV12Agent {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][ValidateSet("frontend", "backend")][string]$Role
    )
    if (-not (Test-Path $Path -PathType Leaf)) { return $false }
    $Content = Get-Content -Raw -Path $Path
    return (
        $Content.Contains("name = `"luna_$Role`"") -and
        $Content.Contains("You are the $Role specialist on a team led by the parent GPT-5.6 Sol.")
    )
}

New-Item -ItemType Directory -Force -Path $AgentDst | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $SkillDst) | Out-Null

# Back up and replace Larkzee Forge files.
Backup-Path -Source $SkillDst -RelativeDestination "current\skill"
if (Test-Path $SkillDst) { Remove-Item -Path $SkillDst -Recurse -Force }
New-Item -ItemType Directory -Force -Path $SkillDst | Out-Null
Copy-Item -Path (Join-Path $SkillSrc "*") -Destination $SkillDst -Recurse -Force

foreach ($Name in $NewAgentFiles) {
    $Destination = Join-Path $AgentDst $Name
    Backup-Path -Source $Destination -RelativeDestination (Join-Path "current\agents" $Name)
    Copy-Item -Path (Join-Path $AgentSrc $Name) -Destination $Destination -Force
}

# Migrate the earlier Sol + Luna package only when its known markers match.
$LegacySkill = Join-Path $UserHome ".agents\skills\sol-luna-dev-team"
$LegacySkillFile = Join-Path $LegacySkill "SKILL.md"
if (Test-Path $LegacySkillFile -PathType Leaf) {
    $LegacySkillContent = Get-Content -Raw -Path $LegacySkillFile
    if ($LegacySkillContent.Contains("name: sol-luna-dev-team")) {
        Backup-Path -Source $LegacySkill -RelativeDestination "legacy\sol-luna-dev-team-skill"
        Remove-Item -Path $LegacySkill -Recurse -Force
    }
}

foreach ($Name in $LegacyAgentFiles) {
    $Legacy = Join-Path $AgentDst $Name
    if (Test-LegacyNamespacedAgent -Path $Legacy) {
        Backup-Path -Source $Legacy -RelativeDestination (Join-Path "legacy\agents" $Name)
        Remove-Item -Path $Legacy -Force
    }
}

foreach ($Role in @("frontend", "backend")) {
    $Legacy = Join-Path $AgentDst "luna_$Role.toml"
    if (Test-LegacyV12Agent -Path $Legacy -Role $Role) {
        Backup-Path -Source $Legacy -RelativeDestination (Join-Path "legacy\agents" "luna_$Role.toml")
        Remove-Item -Path $Legacy -Force
    }
}

$Required = @(
    (Join-Path $SkillDst "SKILL.md"),
    (Join-Path $SkillDst "agents\openai.yaml"),
    (Join-Path $SkillDst "references\RISK_GUIDE.md"),
    (Join-Path $SkillDst "references\POST_RUN_REVIEW_PROMPT.md")
)
$Required += @($NewAgentFiles | ForEach-Object { Join-Path $AgentDst $_ })

foreach ($Path in $Required) {
    if (-not (Test-Path $Path -PathType Leaf)) {
        throw "Installation verification failed: missing $Path"
    }
}

Write-Host ""
Write-Host "Installed Larkzee Forge v$Version."
Write-Host "Skill:  $SkillDst"
Write-Host "Agents: $AgentDst"
if ($BackupUsed) {
    Write-Host "Backup: $BackupRoot"
}
Write-Host ""
Write-Host "Restart Codex and run /skills to verify larkzee-forge."
