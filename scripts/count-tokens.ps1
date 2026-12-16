<#
.SYNOPSIS
  Computes auditable token usage for an AI Factory subagent run from a harness
  transcript JSONL file (Antigravity transcript_full.jsonl / transcript.jsonl or
  Claude Code session JSONL) or plain artifact file.
.DESCRIPTION
  - Returns Precision = "exact" if JSONL records contain explicit usage token fields.
  - Returns Precision = "estimated (~chars/4)" for Antigravity transcripts or plain files.
  - Never fabricates counts; exits non-zero if the target file does not exist.
.EXAMPLE
  .\scripts\count-tokens.ps1 -Path "C:\path\to\transcript_full.jsonl"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Support file:// URIs directly from invoke_subagent logAbsoluteUri
$cleanPath = $Path
if ($cleanPath -match '^file:///') {
    $cleanPath = $cleanPath -replace '^file:///', ''
    $cleanPath = [System.Uri]::UnescapeDataString($cleanPath) -replace '/', '\'
}

# Prefer sibling transcript_full.jsonl when transcript.jsonl is passed (avoids truncated counts)
if ($cleanPath -match 'transcript\.jsonl$') {
    $fullCandidate = $cleanPath -replace 'transcript\.jsonl$', 'transcript_full.jsonl'
    if (Test-Path $fullCandidate) {
        $cleanPath = $fullCandidate
    }
}

if (-not (Test-Path $cleanPath)) {
    Write-Error "File not found: $cleanPath"
    exit 1
}

$lines = Get-Content -Path $cleanPath -Encoding UTF8
$exactInput = [long]0
$exactOutput = [long]0
$hasExact = $false

$estInputChars = [long]0
$estOutputChars = [long]0
$parsedJsonLines = 0

foreach ($line in $lines) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    try {
        $obj = $line | ConvertFrom-Json
        $parsedJsonLines++
    } catch {
        $estInputChars += $line.Length
        continue
    }

    # Check for explicit harness token usage metadata (e.g., Claude Code JSONL)
    $usage = $null
    if ($obj.PSObject.Properties.Name -contains 'usage' -and $obj.usage) {
        $usage = $obj.usage
    } elseif ($obj.PSObject.Properties.Name -contains 'message' -and $obj.message -and ($obj.message.PSObject.Properties.Name -contains 'usage') -and $obj.message.usage) {
        $usage = $obj.message.usage
    }

    if ($usage) {
        $uProps = $usage.PSObject.Properties.Name
        if ($uProps -contains 'input_tokens') { $exactInput += [long]$usage.input_tokens; $hasExact = $true }
        if ($uProps -contains 'cache_read_input_tokens') { $exactInput += [long]$usage.cache_read_input_tokens }
        if ($uProps -contains 'cache_creation_input_tokens') { $exactInput += [long]$usage.cache_creation_input_tokens }
        if ($uProps -contains 'output_tokens') { $exactOutput += [long]$usage.output_tokens; $hasExact = $true }
        if ($uProps -contains 'prompt_tokens') { $exactInput += [long]$usage.prompt_tokens; $hasExact = $true }
        if ($uProps -contains 'completion_tokens') { $exactOutput += [long]$usage.completion_tokens; $hasExact = $true }
    }

    # Antigravity transcript JSONL character-based estimation (~chars/4)
    $stepType = if ($obj.PSObject.Properties.Name -contains 'type') { [string]$obj.type } else { '' }
    $contentLen = if ($obj.PSObject.Properties.Name -contains 'content' -and $obj.content) { ([string]$obj.content).Length } else { 0 }
    $thinkingLen = if ($obj.PSObject.Properties.Name -contains 'thinking' -and $obj.thinking) { ([string]$obj.thinking).Length } else { 0 }
    $toolLen = 0
    if ($obj.PSObject.Properties.Name -contains 'tool_calls' -and $obj.tool_calls) {
        $toolLen = ($obj.tool_calls | ConvertTo-Json -Compress -Depth 6).Length
    }

    if ($stepType -eq 'PLANNER_RESPONSE') {
        $estOutputChars += ($contentLen + $thinkingLen + $toolLen)
    } else {
        $estInputChars += ($contentLen + $toolLen)
    }
}

if ($hasExact) {
    $inTok = $exactInput
    $outTok = $exactOutput
    $totTok = $inTok + $outTok
    $precision = 'exact'
} else {
    $inTok = [long][math]::Ceiling($estInputChars / 4.0)
    $outTok = [long][math]::Ceiling($estOutputChars / 4.0)
    $totTok = $inTok + $outTok
    $precision = 'estimated (~chars/4)'
}

[PSCustomObject]@{
    source_file   = $cleanPath
    input_tokens  = $inTok
    output_tokens = $outTok
    total_tokens  = $totTok
    precision     = $precision
} | ConvertTo-Json -Compress
