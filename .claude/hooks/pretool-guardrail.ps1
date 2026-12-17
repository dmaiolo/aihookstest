# .claude/hooks/pretool-guardrail.ps1
# Reads Claude Code hook JSON from stdin. Exit 0 = Allow, Exit 2 = HARD BLOCK.

$ErrorActionPreference = "SilentlyContinue"
$rawInput = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($rawInput)) { exit 0 }

$hookData = $rawInput | ConvertFrom-Json
$toolName = $hookData.tool_name
$toolInputJson = ($hookData.tool_input | ConvertTo-Json -Compress -Depth 5)

$logPath = Join-Path $PSScriptRoot "audit.log"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Rule 1: Block reading or modifying .env (allow .env.example) or AWS/SSH credentials
if ($toolInputJson -match '(?i)(\.env["''\s\r\n,}]|[/\\]\.env["''\s\r\n,}]|\.aws[/\\]credentials|\.ssh[/\\]id_)' -and
    $toolInputJson -notmatch '(?i)\.env\.example') {
    Add-Content -Path $logPath -Value "[$timestamp] BLOCKED PreToolUse ($toolName): Attempted secret file access -> $toolInputJson"
    [Console]::Error.WriteLine("SECURITY HOOK BLOCKED: Access to .env or local credential files is prohibited by PreToolUse policy. Use .env.example or the central AI Gateway instead.")
    exit 2
}

# Rule 2: Block destructive or risky Bash commands
if ($toolName -eq "Bash") {
    $cmd = $hookData.tool_input.command
    if ($cmd -match '(?i)(rm\s+-rf|curl\s+.*\|\s*(sh|bash)|git\s+push\s+--force|Invoke-Expression|\biex\b)') {
        Add-Content -Path $logPath -Value "[$timestamp] BLOCKED PreToolUse (Bash): Dangerous command -> $cmd"
        [Console]::Error.WriteLine("SECURITY HOOK BLOCKED: Destructive or unvetted remote-execution command detected ($cmd).")
        exit 2
    }
}

Add-Content -Path $logPath -Value "[$timestamp] ALLOWED PreToolUse ($toolName)"
exit 0