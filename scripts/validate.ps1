<#
.SYNOPSIS
  Layer 1 Automated Structural & Contract Validator for AI Factory.
  Checks required canonical files, role sections, JSON/YAML frontmatter,
  4-tier model policy integrity, adapter-to-core parity, and relative links.
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$Errors = New-Object System.Collections.Generic.List[string]
$Checks = 0

function Pass {
    param([string]$Msg)
    $script:Checks++
    Write-Host "  [PASS] $Msg" -ForegroundColor Green
}

function Fail {
    param([string]$Msg)
    $script:Checks++
    $script:Errors.Add($Msg)
    Write-Host "  [FAIL] $Msg" -ForegroundColor Red
}

Write-Host "Running AI Factory Structural & Contract Validator..." -ForegroundColor Cyan

# 1. Required canonical files
$RequiredRoles = @(
    'product-analyst', 'ux-designer', 'architect', 'engineer',
    'qa-engineer', 'code-reviewer', 'security-engineer', 'devops'
)
$RequiredWorkflows = @(
    'track-0-inception', 'track-1-feature', 'track-2-bugfix', 'track-3-hotfix'
)
$RequiredPolicies = @(
    'model-routing', 'quality-gates', 'git-and-numbering', 'deployment-contract', 'learning-loop'
)
$RequiredTemplates = @(
    'project-context', 'ledger', 'lessons', 'run-state',
    '01-spec', '02-ux', '03-plan', '04-threat-model',
    '05-qa-report', '06-code-review', '07-security-audit', '08-release', 'pr-description'
)

$ExpectedFiles = New-Object System.Collections.Generic.List[string]
$ExpectedFiles.Add('core\orchestrator.md')
foreach ($r in $RequiredRoles) { $ExpectedFiles.Add("core\roles\$r.md") }
foreach ($w in $RequiredWorkflows) { $ExpectedFiles.Add("core\workflows\$w.md") }
foreach ($p in $RequiredPolicies) { $ExpectedFiles.Add("core\policies\$p.md") }
foreach ($t in $RequiredTemplates) { $ExpectedFiles.Add("core\templates\$t.md") }
$ExpectedFiles.Add('adapters\antigravity\plugins\ai-factory\plugin.json')
$ExpectedFiles.Add('adapters\antigravity\plugins\ai-factory\rules\AGENTS.md')
$ExpectedFiles.Add('adapters\antigravity\plugins\ai-factory\skills\factory\SKILL.md')
$ExpectedFiles.Add('adapters\claude-code\commands\factory.md')
foreach ($r in $RequiredRoles) { $ExpectedFiles.Add("adapters\claude-code\agents\factory-$r.md") }
$ExpectedFiles.Add('scripts\install.ps1')
$ExpectedFiles.Add('scripts\install.sh')
$ExpectedFiles.Add('scripts\validate.ps1')
$ExpectedFiles.Add('scripts\validate.sh')
$ExpectedFiles.Add('scripts\count-tokens.ps1')
$ExpectedFiles.Add('scripts\count-tokens.sh')

$missingFiles = 0
foreach ($rel in $ExpectedFiles) {
    $full = Join-Path $RepoRoot $rel
    if (-not (Test-Path $full)) {
        Fail "Missing required file: $rel"
        $missingFiles++
    }
}
if ($missingFiles -eq 0) {
    Pass "All $($ExpectedFiles.Count) required canonical, adapter, and script files exist"
}

# 2. Validate mandatory headings in all 8 role specs
$RequiredRoleHeadings = @(
    '## Mission', '## Required Inputs', '## Responsibilities',
    '## Constraints & Non-Goals', '## Outputs', '## Handoff Checklist'
)
$roleHeadingErrors = 0
foreach ($r in $RequiredRoles) {
    $p = Join-Path $RepoRoot "core\roles\$r.md"
    if (Test-Path $p) {
        $text = Get-Content -Path $p -Raw -Encoding UTF8
        foreach ($h in $RequiredRoleHeadings) {
            if ($text -notmatch "(?m)^$([regex]::Escape($h))\s*$") {
                Fail "Role core/roles/$r.md missing required heading: $h"
                $roleHeadingErrors++
            }
        }
    }
}
if ($roleHeadingErrors -eq 0) {
    Pass "All 8 role specs contain all 6 mandatory contract headings"
}

# 3. Validate Antigravity plugin.json
$pluginJsonPath = Join-Path $RepoRoot 'adapters\antigravity\plugins\ai-factory\plugin.json'
try {
    $pj = (Get-Content -Path $pluginJsonPath -Raw -Encoding UTF8) | ConvertFrom-Json
    if ($pj.name -eq 'ai-factory') {
        Pass "Antigravity plugin.json is valid JSON with name 'ai-factory'"
    } else {
        Fail "Antigravity plugin.json name expected 'ai-factory', got '$($pj.name)'"
    }
} catch {
    Fail "Antigravity plugin.json invalid JSON: $_"
}

# 4. Validate YAML frontmatter in Antigravity SKILL.md & Claude Code command/agents
function Test-Frontmatter {
    param([string]$RelPath, [string[]]$RequiredKeys)
    $full = Join-Path $RepoRoot $RelPath
    $raw = Get-Content -Path $full -Raw -Encoding UTF8
    if ($raw -notmatch '(?s)^---\r?\n(.+?)\r?\n---') {
        Fail "Missing YAML frontmatter in $RelPath"
        return
    }
    $fm = $Matches[1]
    foreach ($k in $RequiredKeys) {
        if ($fm -notmatch "(?m)^$([regex]::Escape($k))\s*:") {
            Fail "Frontmatter in $RelPath missing key '$k'"
            return
        }
    }
    Pass "Valid YAML frontmatter: $RelPath"
}

Test-Frontmatter -RelPath 'adapters\antigravity\plugins\ai-factory\skills\factory\SKILL.md' -RequiredKeys @('name', 'description')
Test-Frontmatter -RelPath 'adapters\claude-code\commands\factory.md' -RequiredKeys @('description')
foreach ($r in $RequiredRoles) {
    Test-Frontmatter -RelPath "adapters\claude-code\agents\factory-$r.md" -RequiredKeys @('name', 'description', 'model')
}

# 5. Adapter-to-core parity check
$orchText = Get-Content -Path (Join-Path $RepoRoot 'core\orchestrator.md') -Raw -Encoding UTF8
$skillText = Get-Content -Path (Join-Path $RepoRoot 'adapters\antigravity\plugins\ai-factory\skills\factory\SKILL.md') -Raw -Encoding UTF8
$ccCmdText = Get-Content -Path (Join-Path $RepoRoot 'adapters\claude-code\commands\factory.md') -Raw -Encoding UTF8
$parityErrors = 0
foreach ($r in $RequiredRoles) {
    $agentId = "factory-$r"
    if ($orchText -notmatch [regex]::Escape($agentId)) {
        Fail "core/orchestrator.md does not reference $agentId"
        $parityErrors++
    }
    if ($skillText -notmatch [regex]::Escape($agentId)) {
        Fail "Antigravity SKILL.md does not reference $agentId"
        $parityErrors++
    }
    if ($ccCmdText -notmatch [regex]::Escape($agentId)) {
        Fail "Claude Code factory.md does not reference $agentId"
        $parityErrors++
    }
    $ccAgentText = Get-Content -Path (Join-Path $RepoRoot "adapters\claude-code\agents\$agentId.md") -Raw -Encoding UTF8
    if ($ccAgentText -notmatch [regex]::Escape("core/roles/$r.md")) {
        Fail "Claude Code agent $agentId.md does not reference core/roles/$r.md"
        $parityErrors++
    }
}
if ($parityErrors -eq 0) {
    Pass "100% adapter-to-core parity verified across all 8 specialist roles"
}

# 6. 4-tier model policy & Antigravity max -> inherit integrity
$modelPolicy = Get-Content -Path (Join-Path $RepoRoot 'core\policies\model-routing.md') -Raw -Encoding UTF8
$tierErrors = 0
foreach ($tier in @('`light`', '`standard`', '`strong`', '`max`')) {
    if ($modelPolicy -notmatch [regex]::Escape($tier)) {
        Fail "model-routing.md missing tier $tier"
        $tierErrors++
    }
}
if ($modelPolicy -notmatch 'flash_lite' -or $modelPolicy -notmatch '`inherit`' -or $skillText -notmatch 'Model: "inherit"') {
    Fail "Antigravity 4-tier mapping (flash_lite/flash/pro/inherit) incomplete"
    $tierErrors++
}
if ($tierErrors -eq 0) {
    Pass "4-tier deterministic model ladder & max->inherit mapping verified"
}

# 7. Zero broken relative Markdown links across README.md, core/, adapters/
$mdFiles = @()
$mdFiles += Get-Item (Join-Path $RepoRoot 'README.md')
$mdFiles += Get-ChildItem -Path (Join-Path $RepoRoot 'core') -Recurse -Filter '*.md'
$mdFiles += Get-ChildItem -Path (Join-Path $RepoRoot 'adapters') -Recurse -Filter '*.md'

$brokenLinks = 0
$linkPattern = '\[[^\]]+\]\((\.\.?/[^)#\s]+)'
foreach ($mf in $mdFiles) {
    $content = Get-Content -Path $mf.FullName -Raw -Encoding UTF8
    $matches = [regex]::Matches($content, $linkPattern)
    foreach ($m in $matches) {
        $relTarget = $m.Groups[1].Value
        if ($relTarget -match '[<>]') { continue }
        $resolved = Join-Path $mf.DirectoryName $relTarget
        if (-not (Test-Path -LiteralPath $resolved)) {
            $relSrc = $mf.FullName.Substring($RepoRoot.Length + 1)
            Fail "Broken relative link in $relSrc -> $relTarget"
            $brokenLinks++
        }
    }
}
if ($brokenLinks -eq 0) {
    Pass "Zero broken relative Markdown links across $($mdFiles.Count) files"
}

Write-Host ""
if ($Errors.Count -gt 0) {
    Write-Host "VALIDATION FAILED: $($Errors.Count) error(s) out of $Checks checks." -ForegroundColor Red
    exit 1
}

Write-Host "VALIDATION PASSED: All $Checks checks passed with 0 errors." -ForegroundColor Green
exit 0
