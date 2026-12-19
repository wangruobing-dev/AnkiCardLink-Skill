[CmdletBinding()]
param([string]$SkillsDir)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = Join-Path $repoRoot 'skills/ankicardlink'
if (-not $SkillsDir) {
    $codexRoot = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path ([Environment]::GetFolderPath('UserProfile')) '.codex' }
    $SkillsDir = Join-Path $codexRoot 'skills'
}
$skillsRoot = [IO.Path]::GetFullPath($SkillsDir)
$targetDir = Join-Path $skillsRoot 'ankicardlink'
$files = @('SKILL.md', 'agents/openai.yaml')
$strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)
foreach ($file in $files) {
    $sourceFile = Join-Path $sourceDir $file
    if (-not (Test-Path -LiteralPath $sourceFile -PathType Leaf)) { throw "Missing source file: $sourceFile" }
    $null = $strictUtf8.GetString([IO.File]::ReadAllBytes($sourceFile))
}
if ((Get-Content -LiteralPath (Join-Path $sourceDir 'SKILL.md') -Encoding UTF8 -Raw) -notmatch '(?m)^name: ankicardlink\s*$') {
    throw 'Unexpected skill identity. Installation stopped.'
}
if ([IO.Path]::GetFullPath($sourceDir).TrimEnd('\', '/') -eq $targetDir.TrimEnd('\', '/')) {
    throw 'Source and installation directories must differ.'
}
# Do not write through links into an unexpected installation location.
foreach ($checkPath in @($targetDir, (Join-Path $targetDir 'agents')) + @($files | ForEach-Object { Join-Path $targetDir $_ })) {
    if ((Test-Path -LiteralPath $checkPath) -and ((Get-Item -LiteralPath $checkPath -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Linked installation path is not supported: $checkPath"
    }
}
$changed = @($files | Where-Object {
    $targetFile = Join-Path $targetDir $_
    -not (Test-Path -LiteralPath $targetFile -PathType Leaf) -or
        (Get-FileHash -LiteralPath (Join-Path $sourceDir $_) -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $targetFile -Algorithm SHA256).Hash
})
if ($changed.Count -eq 0) {
    Write-Output "Already up to date: $targetDir"
    return
}
$backupDir = $null
if (Test-Path -LiteralPath $targetDir) {
    $backupRoot = Join-Path (Split-Path -Parent $skillsRoot) 'skill-backups/ankicardlink'
    $backupDir = Join-Path $backupRoot ((Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Get-ChildItem -LiteralPath $targetDir -Force | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $backupDir -Recurse -Force }
    Write-Output "Backup: $backupDir"
}
$written = @()
try {
    New-Item -ItemType Directory -Path (Join-Path $targetDir 'agents') -Force | Out-Null
    foreach ($file in $files) {
        $written += $file
        Copy-Item -LiteralPath (Join-Path $sourceDir $file) -Destination (Join-Path $targetDir $file) -Force
        if ((Get-FileHash -LiteralPath (Join-Path $sourceDir $file) -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath (Join-Path $targetDir $file) -Algorithm SHA256).Hash) {
            throw "Installed hash mismatch: $file"
        }
    }
} catch {
    # Restore only the files this installer attempted to change.
    foreach ($file in $written) {
        $targetFile = Join-Path $targetDir $file
        if ($backupDir -and (Test-Path -LiteralPath (Join-Path $backupDir $file) -PathType Leaf)) {
            Copy-Item -LiteralPath (Join-Path $backupDir $file) -Destination $targetFile -Force
        } elseif (Test-Path -LiteralPath $targetFile -PathType Leaf) {
            Remove-Item -LiteralPath $targetFile -Force
        }
    }
    throw
}
Write-Output "Installed AnkiCardLink: $targetDir"
