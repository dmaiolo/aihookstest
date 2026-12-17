# .claude/hooks/posttool-audit.ps1
# Fires AFTER Edit or Write completes to maintain an audit trail & scan for leaked keys.

$ErrorActionPreference = "SilentlyContinue"
$rawInput = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($rawInput)) { exit 0 }

$hookData = $rawInput | ConvertFrom-Json
$toolName = $hookData.tool_name
$filePath = $hookData.tool_input.file_path

$logPath = Join-Path $PSScriptRoot "audit.log"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $logPath -Value "[$timestamp] PostToolUse ($toolName) modified: $filePath"

if ($filePath -and (Test-Path $filePath)) {
    $content = Get-Content -Path $filePath -Raw
    if ($content -match '(sk-ant-[a-zA-Z0-9_-]{10,}|AKIA[0-9A-Z]{16})') {
        Add-Content -Path $logPath -Value "[$timestamp] WARNING: Potential hardcoded secret detected in $filePath!"
        [Console]::Error.WriteLine("WARNING: Potential API key/AWS key detected in $filePath. Remove hardcoded secrets immediately.")
        exit 2
    }
}
exit 0