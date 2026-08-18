$ErrorActionPreference = "Stop"

$UserHome = [Environment]::GetFolderPath("UserProfile")
$CodexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $UserHome ".codex" }
$Version = (Get-Content -Raw -Path (Join-Path $PSScriptRoot "VERSION")).Trim()
$SkillDst = Join-Path $UserHome ".agents\skills\larkzee-forge"
$AgentDst = Join-Path $CodexHome "agents"

if (Test-Path $SkillDst) {
    Remove-Item -Path $SkillDst -Recurse -Force
}

foreach ($Name in @(
    "larkzee_forge_frontend_recon.toml",
    "larkzee_forge_frontend_impl.toml",
    "larkzee_forge_backend_recon.toml",
    "larkzee_forge_backend_impl.toml"
)) {
    $Path = Join-Path $AgentDst $Name
    if (Test-Path $Path) { Remove-Item -Path $Path -Force }
}

Write-Host "Uninstalled Larkzee Forge v$Version. Historical backups were preserved."
