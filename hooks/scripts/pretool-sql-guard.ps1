# PreToolUse guard that forces confirmation when run_command executes
# SQL mutations (UPDATE/DELETE/DROP/TRUNCATE/ALTER/INSERT/MERGE),
# external sqlcmd -i scripts, or non-metadata EXEC/EXECUTE calls
# without a ROLLBACK or SET NOEXEC ON safeguard.
$ErrorActionPreference = 'Stop'
try {
    $rawInput = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Write-Output '{}'
        exit 0
    }

    $payload = $rawInput | ConvertFrom-Json
    $cmdLine = ''
    if ($payload.toolCall -and $payload.toolCall.args -and $payload.toolCall.args.CommandLine) {
        $cmdLine = [string]$payload.toolCall.args.CommandLine
    }

    if ([string]::IsNullOrWhiteSpace($cmdLine)) {
        Write-Output '{}'
        exit 0
    }

    $looksLikeSql = ($cmdLine -match '(?i)\b(sqlcmd|Invoke-Sqlcmd|SqlCommand)\b')
    if (-not $looksLikeSql) {
        Write-Output '{}'
        exit 0
    }

    # Catch mutations, case-sensitive sqlcmd -i script files (ignoring -I QUOTED_IDENTIFIER ON),
    # and non-metadata EXEC/EXECUTE stored procedure calls unless guarded.
    $hasMutation = ($cmdLine -match '(?i)\b(UPDATE|DELETE|DROP|TRUNCATE|ALTER|INSERT|MERGE)\b')
    $hasScriptFile = ($cmdLine -cmatch '(?:^|\s)-i\s+')
    $hasExecProc = ($cmdLine -match '(?i)\bEXEC(?:UTE)?\s+(?!sp_helptext\b|sp_help\b|sp_columns\b|sp_tables\b|sp_depends\b|sp_spaceused\b|sp_who2?\b|sp_databases\b|sp_stored_procedures\b)[A-Za-z0-9_.\[\]]+')
    if (-not ($hasMutation -or $hasScriptFile -or $hasExecProc)) {
        Write-Output '{}'
        exit 0
    }

    $hasSafeguard = ($cmdLine -match '(?i)\bROLLBACK\b') -or ($cmdLine -match '(?i)\bSET\s+NOEXEC\s+ON\b')
    if ($hasSafeguard) {
        Write-Output '{}'
        exit 0
    }

    $flagReason = if ($hasMutation) {
        'SQL mutation detected in run_command without a ROLLBACK or SET NOEXEC ON safeguard. Verify target database and confirm before running.'
    }
    elseif ($hasScriptFile) {
        'sqlcmd external script (-i) detected in run_command without a ROLLBACK or SET NOEXEC ON safeguard. Review the script and confirm before running.'
    }
    else {
        'SQL EXEC/EXECUTE stored procedure call detected in run_command without a ROLLBACK or SET NOEXEC ON safeguard. Confirm it is read-only or wrapped in a rollback transaction.'
    }

    @{
        decision = 'force_ask'
        reason   = $flagReason
    } | ConvertTo-Json -Compress
}
catch {
    Write-Output '{}'
}
exit 0
