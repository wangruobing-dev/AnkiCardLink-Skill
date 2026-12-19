[CmdletBinding()]
param([string]$SkillsDir)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is required. Install Git or download the latest repository ZIP and run install.ps1.' }
$null = & git -C $repoRoot rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { throw 'Not a Git checkout. Download the latest ZIP and run install.ps1, or clone the repository.' }
$changes = & git -C $repoRoot status --porcelain
if ($LASTEXITCODE -ne 0) { throw 'Unable to inspect Git status.' }
if ($changes) { throw 'Local changes found. Commit, stash or move them before updating.' }
$null = & git -C $repoRoot rev-parse --abbrev-ref --symbolic-full-name '@{u}'
if ($LASTEXITCODE -ne 0) { throw 'No upstream branch configured. Clone the GitHub repository or configure an upstream branch first.' }
& git -C $repoRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'Git update failed. Installed skill was not changed.' }
& (Join-Path $PSScriptRoot 'install.ps1') -SkillsDir $SkillsDir
