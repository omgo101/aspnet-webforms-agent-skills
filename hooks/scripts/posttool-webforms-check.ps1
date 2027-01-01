# PostToolUse sanity check after edit_file/write_file to catch
# .NET Framework 4.5 / C# 5.0 syntax incompatibilities, brace mismatches,
# and invalid ASPX <%-- --%> server comments immediately.
$ErrorActionPreference = 'Stop'
try {
    $rawInput = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Write-Output '{}'
        exit 0
    }

    $payload = $rawInput | ConvertFrom-Json
    if ($payload.error) {
        Write-Output '{}'
        exit 0
    }

    $targetPath = ''
    if ($payload.toolCall -and $payload.toolCall.args) {
        if ($payload.toolCall.args.Path) {
            $targetPath = [string]$payload.toolCall.args.Path
        }
        elseif ($payload.toolCall.args.TargetFile) {
            $targetPath = [string]$payload.toolCall.args.TargetFile
        }
    }

    if ([string]::IsNullOrWhiteSpace($targetPath) -or -not (Test-Path -LiteralPath $targetPath -PathType Leaf)) {
        Write-Output '{}'
        exit 0
    }

    $ext = [IO.Path]::GetExtension($targetPath).ToLowerInvariant()
    $warnings = New-Object System.Collections.Generic.List[string]

    if ($ext -eq '.aspx' -or $ext -eq '.master' -or $ext -eq '.ascx') {
        $text = [IO.File]::ReadAllText($targetPath)
        if ($text -match '<asp:[A-Za-z0-9_]+\b[^>]*<%--') {
            $warnings.Add('Found <%-- ... --%> comment inside an <asp:...> server tag (causes ASPPARSE error). Move the comment above the tag.')
        }
        # Strip valid <%-- ... --%> comments before checking for stray spaces or unmatched/nested delimiters.
        $textWithoutValidServerComments = [System.Text.RegularExpressions.Regex]::Replace($text, '<%--[\s\S]*?--%>', '')
        if ($textWithoutValidServerComments -match '<%\s+--|--\s+%>') {
            $warnings.Add('Found malformed ASPX server comment with stray space (<% -- or -- %>). Use <%-- ... --%> without spaces.')
        }
        if ($textWithoutValidServerComments -match '<%--|--%>') {
            $warnings.Add('Found unmatched/nested <%-- or --%> delimiter (likely a closing delimiter inside another ASPX comment causing early termination into HTML/JS).')
        }
    }
    elseif ($ext -eq '.cs') {
        $lines = [IO.File]::ReadAllLines($targetPath)
        for ($i = 0; $i -lt $lines.Count; $i++) {
            $line = $lines[$i]
            $trimmed = $line.TrimStart()
            if ($trimmed.StartsWith('//')) { continue }
            # Catch C# 6+ interpolated strings ($"..." and $@"...") and C# 8 ??=.
            if ($line -match '(^|[^\\A-Za-z0-9_])\$@?"[^"]*\{') {
                $warnings.Add(('Line ' + ($i + 1) + ': C# 6 interpolated string is unsupported in C# 5.0 / .NET 4.5.'))
            }
            if ($line -match '\?\?=') {
                $warnings.Add("Line $($i + 1): null-coalescing assignment (??=) is unsupported in C# 5.0 / .NET 4.5.")
            }
            if ($line -match '\bnameof\s*\(') {
                $warnings.Add("Line $($i + 1): nameof() is unsupported in C# 5.0 / .NET 4.5.")
            }
            if ($line -match '\?\.\w') {
                $warnings.Add("Line $($i + 1): null-conditional operator (?.) is unsupported in C# 5.0 / .NET 4.5.")
            }
            # REASON: [2027-01-01 16:08 IST] Catch C# 7 inline 'out' declarations while excluding valid C# 5.0 single-line and multi-line method/delegate parameter signatures.
            if ($line -match '\bout\s+var\s+[A-Za-z_]\w*') {
                $warnings.Add("Line $($i + 1): C# 7 inline 'out var' declaration is unsupported in C# 5.0 / .NET 4.5. Declare the variable before the call.")
            }
            elseif ($line -match '\bout\s+(?:int|long|short|byte|bool|decimal|double|float|string|DateTime|Guid)\s+[A-Za-z_]\w*') {
                $sigPattern = '^\s*(?:(?:public|private|protected|internal|static|virtual|override|abstract|sealed|extern|new|partial|async)\s+)+[\w<>\[\],\.\?]+\s+[A-Za-z_]\w*\s*(?:<[^>]+>)?\s*\('
                $isMethodSig = ($line -match $sigPattern -and $trimmed -notmatch ';\s*$')
                if (-not $isMethodSig -and $trimmed -notmatch ';\s*$') {
                    for ($k = $i - 1; $k -ge [Math]::Max(0, $i - 4); $k--) {
                        $prev = $lines[$k].Trim()
                        if ($prev -match $sigPattern) { $isMethodSig = $true; break }
                        if (-not $prev.EndsWith(',')) { break }
                    }
                }
                if (-not $isMethodSig) {
                    $warnings.Add("Line $($i + 1): C# 7 inline 'out' variable declaration is unsupported in C# 5.0 / .NET 4.5. Declare the variable before the call.")
                }
            }
            if ($warnings.Count -ge 5) { break }
        }

        # String- and comment-aware curly-brace balance check for C# files.
        $csText = [IO.File]::ReadAllText($targetPath)
        $csLen = $csText.Length; $idx = 0; $depth = 0; $ln = 1; $firstNegLine = -1
        while ($idx -lt $csLen) {
            $ch = $csText[$idx]
            if ($ch -eq "`n") { $ln++; $idx++; continue }
            if ($ch -eq '/' -and ($idx + 1) -lt $csLen) {
                if ($csText[$idx + 1] -eq '/') {
                    $idx += 2; while ($idx -lt $csLen -and $csText[$idx] -ne "`n") { $idx++ }; continue
                }
                if ($csText[$idx + 1] -eq '*') {
                    $idx += 2
                    while ($idx -lt ($csLen - 1) -and -not ($csText[$idx] -eq '*' -and $csText[$idx + 1] -eq '/')) {
                        if ($csText[$idx] -eq "`n") { $ln++ }
                        $idx++
                    }
                    $idx += 2; continue
                }
            }
            # REASON: [2027-01-01 16:08 IST] Inspect verbatim @"..." SQL strings for accidental C# '//' line comments (invalid T-SQL) while ignoring URLs like http:// or https://.
            if ($ch -eq '@' -and ($idx + 1) -lt $csLen -and $csText[$idx + 1] -eq '"') {
                $vsStartLine = $ln
                $vsInnerStart = $idx + 2
                $vsInnerEnd = $csLen
                $idx += 2
                while ($idx -lt $csLen) {
                    if ($csText[$idx] -eq "`n") { $ln++ }
                    elseif ($csText[$idx] -eq '"') {
                        if (($idx + 1) -lt $csLen -and $csText[$idx + 1] -eq '"') { $idx++ }
                        else { $vsInnerEnd = $idx; $idx++; break }
                    }
                    $idx++
                }
                if ($warnings.Count -lt 10 -and $vsInnerEnd -gt $vsInnerStart) {
                    $vsText = $csText.Substring($vsInnerStart, $vsInnerEnd - $vsInnerStart)
                    if (($vsText -match '(?m)^[ \t]*//') -and ($vsText -match '(?i)\b(SELECT|INSERT|UPDATE|DELETE|FROM|WHERE|JOIN|EXEC(?:UTE)?|DECLARE|BEGIN|MERGE)\b')) {
                        $warnings.Add("Line $($vsStartLine): Found C# '//' comment inside a verbatim @`"...`" SQL string (invalid T-SQL). Use SQL '--' comments inside the string or place C# '//' comments above the string.")
                    }
                }
                continue
            }
            if ($ch -eq '"') {
                $idx++
                while ($idx -lt $csLen) {
                    if ($csText[$idx] -eq '\') { $idx += 2; continue }
                    if ($csText[$idx] -eq "`n") { $ln++; $idx++; break }
                    if ($csText[$idx] -eq '"') { $idx++; break }
                    $idx++
                }
                continue
            }
            if ($ch -eq "'") {
                $idx++
                while ($idx -lt $csLen) {
                    if ($csText[$idx] -eq '\') { $idx += 2; continue }
                    if ($csText[$idx] -eq "`n") { $ln++; $idx++; break }
                    if ($csText[$idx] -eq "'") { $idx++; break }
                    $idx++
                }
                continue
            }
            if ($ch -eq '{') { $depth++ }
            elseif ($ch -eq '}') {
                $depth--
                if ($depth -lt 0 -and $firstNegLine -lt 0) { $firstNegLine = $ln }
            }
            $idx++
        }
        if ($firstNegLine -ge 0) {
            $warnings.Add("Brace mismatch: extra closing '}' first detected at line $firstNegLine (possible missing opening '{' or deleted block). Re-read surrounding method and run aspnet_compiler.exe.")
        }
        elseif ($depth -ne 0) {
            $warnings.Add("Brace mismatch: unclosed '{' blocks at end of file (net depth=$depth). Re-read edited method and run aspnet_compiler.exe.")
        }
    }

    if ($warnings.Count -gt 0) {
        $msg = "Edit saved to $targetPath, but PostToolUse .NET 4.5 / ASPX check flagged:`n- " + ($warnings -join "`n- ")
        @{
            overwriteResult = $msg
        } | ConvertTo-Json -Compress
        exit 0
    }

    Write-Output '{}'
}
catch {
    Write-Output '{}'
}
exit 0
