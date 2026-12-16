<#
.SYNOPSIS
  Globally registers AI Factory for Antigravity and Claude Code without copying
  factory internals into any target application repository.
.EXAMPLE
  .\scripts\install.ps1
  .\scripts\install.ps1 -Check
  .\scripts\install.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [switch]$Check,
    [switch]$Uninstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$RepoRootPosix = $RepoRoot -replace '\\', '/'
$AgyPluginsDirPosix = "$RepoRootPosix/adapters/antigravity/plugins"
$HomeDir = [Environment]::GetFolderPath('UserProfile')

$AgyConfigDir = Join-Path $HomeDir '.gemini\config'
$AgyPluginsJson = Join-Path $AgyConfigDir 'plugins.json'

$ClaudeDir = Join-Path $HomeDir '.claude'
$ClaudeCommandsDir = Join-Path $ClaudeDir 'commands'
$ClaudeAgentsDir = Join-Path $ClaudeDir 'agents'

$SrcClaudeCmd = Join-Path $RepoRoot 'adapters\claude-code\commands\factory.md'
$SrcClaudeAgentsDir = Join-Path $RepoRoot 'adapters\claude-code\agents'

function Get-RenderedContent {
    param([string]$FilePath)
    $raw = Get-Content -Path $FilePath -Raw -Encoding UTF8
    return $raw.Replace('{{AI_FACTORY_ROOT}}', $RepoRootPosix)
}

function Write-Utf8NoBom {
    param([string]$Path, [string]$Content)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Read-PluginsJson {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        return [PSCustomObject]@{ entries = @() }
    }
    $raw = Get-Content -Path $Path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [PSCustomObject]@{ entries = @() }
    }
    $obj = $raw | ConvertFrom-Json
    if (-not ($obj.PSObject.Properties.Name -contains 'entries')) {
        $obj | Add-Member -MemberType NoteProperty -Name 'entries' -Value @()
    }
    return $obj
}

if ($Check) {
    $errors = New-Object System.Collections.Generic.List[string]
    Write-Host "AI Factory Doctor Check (Repo: $RepoRootPosix)" -ForegroundColor Cyan

    # 1. Check Antigravity plugins.json
    if (-not (Test-Path $AgyPluginsJson)) {
        $errors.Add("Antigravity config missing: $AgyPluginsJson")
    } else {
        $cfg = Read-PluginsJson -Path $AgyPluginsJson
        $found = $false
        foreach ($entry in @($cfg.entries)) {
            if ($entry -and $entry.path -eq $AgyPluginsDirPosix) {
                $found = $true
                break
            }
        }
        if ($found) {
            Write-Host "  [OK] Antigravity plugins.json registers $AgyPluginsDirPosix" -ForegroundColor Green
        } else {
            $errors.Add("Antigravity plugins.json does not register $AgyPluginsDirPosix")
        }
    }

    # 2. Check Claude Code /factory command
    $dstCmd = Join-Path $ClaudeCommandsDir 'factory.md'
    if (-not (Test-Path $dstCmd)) {
        $errors.Add("Claude Code command missing: $dstCmd")
    } else {
        $actual = Get-Content -Path $dstCmd -Raw -Encoding UTF8
        $expected = Get-RenderedContent -FilePath $SrcClaudeCmd
        if ($actual -ne $expected) {
            $errors.Add("Claude Code command out of sync: $dstCmd (run install.ps1)")
        } else {
            Write-Host "  [OK] Claude Code command synced: $dstCmd" -ForegroundColor Green
        }
    }

    # 3. Check Claude Code 8 agents
    $agentFiles = Get-ChildItem -Path $SrcClaudeAgentsDir -Filter 'factory-*.md'
    foreach ($af in $agentFiles) {
        $dstAgent = Join-Path $ClaudeAgentsDir $af.Name
        if (-not (Test-Path $dstAgent)) {
            $errors.Add("Claude Code agent missing: $dstAgent")
        } else {
            $actual = Get-Content -Path $dstAgent -Raw -Encoding UTF8
            $expected = Get-RenderedContent -FilePath $af.FullName
            if ($actual -ne $expected) {
                $errors.Add("Claude Code agent out of sync: $dstAgent (run install.ps1)")
            } else {
                Write-Host "  [OK] Claude Code agent synced: $($af.Name)" -ForegroundColor Green
            }
        }
    }

    if ($errors.Count -gt 0) {
        Write-Host ""
        Write-Host "Doctor check FAILED ($($errors.Count) issue(s)):" -ForegroundColor Red
        foreach ($e in $errors) { Write-Host "  - $e" -ForegroundColor Red }
        exit 1
    }

    Write-Host ""
    Write-Host "All global AI Factory registrations are healthy and in sync." -ForegroundColor Green
    exit 0
}

if ($Uninstall) {
    Write-Host "Uninstalling global AI Factory registrations..." -ForegroundColor Yellow

    if (Test-Path $AgyPluginsJson) {
        $cfg = Read-PluginsJson -Path $AgyPluginsJson
        $filtered = @()
        foreach ($entry in @($cfg.entries)) {
            if ($entry -and $entry.path -ne $AgyPluginsDirPosix) {
                $filtered += $entry
            }
        }
        $cfg.entries = $filtered
        $json = $cfg | ConvertTo-Json -Depth 10
        Write-Utf8NoBom -Path $AgyPluginsJson -Content ($json + "`n")
        Write-Host "  [REMOVED] Antigravity plugin entry from $AgyPluginsJson" -ForegroundColor Green
    }

    $dstCmd = Join-Path $ClaudeCommandsDir 'factory.md'
    if (Test-Path $dstCmd) {
        Remove-Item -Path $dstCmd -Force
        Write-Host "  [REMOVED] $dstCmd" -ForegroundColor Green
    }

    $agentFiles = Get-ChildItem -Path $SrcClaudeAgentsDir -Filter 'factory-*.md'
    foreach ($af in $agentFiles) {
        $dstAgent = Join-Path $ClaudeAgentsDir $af.Name
        if (Test-Path $dstAgent) {
            Remove-Item -Path $dstAgent -Force
            Write-Host "  [REMOVED] $dstAgent" -ForegroundColor Green
        }
    }

    Write-Host "Uninstall complete." -ForegroundColor Green
    exit 0
}

# Default: Install / Sync globally
Write-Host "Registering AI Factory globally (Repo: $RepoRootPosix)..." -ForegroundColor Cyan

# 1. Antigravity plugins.json
if (-not (Test-Path $AgyConfigDir)) {
    New-Item -ItemType Directory -Path $AgyConfigDir -Force | Out-Null
}
$cfg = Read-PluginsJson -Path $AgyPluginsJson
$exists = $false
foreach ($entry in @($cfg.entries)) {
    if ($entry -and $entry.path -eq $AgyPluginsDirPosix) {
        $exists = $true
        break
    }
}
if (-not $exists) {
    $newList = @()
    foreach ($entry in @($cfg.entries)) { $newList += $entry }
    $newList += [PSCustomObject]@{ path = $AgyPluginsDirPosix }
    $cfg.entries = $newList
    $json = $cfg | ConvertTo-Json -Depth 10
    Write-Utf8NoBom -Path $AgyPluginsJson -Content ($json + "`n")
    Write-Host "  [OK] Registered Antigravity plugin path in $AgyPluginsJson" -ForegroundColor Green
} else {
    Write-Host "  [OK] Antigravity plugin path already registered in $AgyPluginsJson" -ForegroundColor Green
}

# 2. Claude Code /factory command + 8 thin agents
if (-not (Test-Path $ClaudeCommandsDir)) {
    New-Item -ItemType Directory -Path $ClaudeCommandsDir -Force | Out-Null
}
if (-not (Test-Path $ClaudeAgentsDir)) {
    New-Item -ItemType Directory -Path $ClaudeAgentsDir -Force | Out-Null
}

$dstCmd = Join-Path $ClaudeCommandsDir 'factory.md'
Write-Utf8NoBom -Path $dstCmd -Content (Get-RenderedContent -FilePath $SrcClaudeCmd)
Write-Host "  [OK] Installed Claude Code command: $dstCmd" -ForegroundColor Green

$agentFiles = Get-ChildItem -Path $SrcClaudeAgentsDir -Filter 'factory-*.md'
foreach ($af in $agentFiles) {
    $dstAgent = Join-Path $ClaudeAgentsDir $af.Name
    Write-Utf8NoBom -Path $dstAgent -Content (Get-RenderedContent -FilePath $af.FullName)
    Write-Host "  [OK] Installed Claude Code agent: $($af.Name)" -ForegroundColor Green
}

Write-Host ""
Write-Host "AI Factory is now globally available from any app repository!" -ForegroundColor Green
Write-Host "Verify anytime with: .\scripts\install.ps1 -Check" -ForegroundColor Cyan
