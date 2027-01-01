---
name: webforms-build-and-sql-verify
description: >-
  Reference runbook for compiling .NET Framework 4.5 ASP.NET WebForms sites with
  aspnet_compiler.exe and safely testing SQL queries in rolled-back transactions
  on SQL Server. Use as a helper without limiting your own debugging knowledge
  or live verification.
---

# WebForms Build & Safe SQL Verification Runbook

> **Note — Reference Helper Only:**
> Always inspect live `.aspx`/`.aspx.cs` code, live SQL table/column schemas, and actual compiler/runtime output directly. If any note here differs from the live environment, trust the live environment.

Use these build and rollback checks when verifying edits to `.aspx`, `.aspx.cs`, `App_Code/*.cs`, or SQL queries.

## 1. ASP.NET Precompilation Build Check
Run WebForms compilation using `.NET 4.x` `aspnet_compiler.exe` to a **fresh temporary directory** each time (reusing an old temp folder with `-f` can occasionally throw `error ASPRUNTIME: Object reference not set`):

```powershell
$outDir = "C:\Windows\Temp\WebFormsBuild_" + (Get-Date -Format "yyyyMMdd_HHmmss")
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe -v / -p "<PATH_TO_YOUR_WEBFORMS_SITE>" -u -f $outDir
```

Omit `-u` when verifying `.aspx`/`.master`/`.ascx` markup edits so inline `<% ... %>` blocks are compiled too. Check `$LASTEXITCODE -eq 0` and verify zero new errors or warnings in modified files.

## 2. Pre-Edit & Post-Edit Checklist
- **Valid ASPX comments (`<%-- ... --%>`):** Place them *before* `<asp:...>` tags (never inside, which causes `ASPPARSE`), with no space inside `<%--` or `--%>` (a space compiles the block as C#). Never write a closing delimiter inside another ASPX comment (ASPX comments do not nest; an inner closer terminates the comment early and leaks prose directly into HTML or `<script>`, breaking JavaScript). Inside `<script>`, prefer `//` comments.
- **No C# 6+ features:** Strictly C# 5.0 (`.NET Framework 4.5`). Avoid `$""`, `?.`, `??=`, `nameof()`, pattern matching, and inline `out var`.
- **Guarded `DropDownList` PostBacks:** When filter dropdowns may be hidden (`Visible="false"`) or carry placeholder items like `"Select"`, guard empty/placeholder values safely on postbacks.
- **Avoid `AutoPostBack="true"` on text inputs without handlers** inside an `UpdatePanel`, because blur postbacks can collide with Save/Submit button clicks.
- **Keep edits safe on large/mixed-CRLF files:** Never place C# `//` comments inside `@"..."` SQL strings (use T-SQL `--` comments inside SQL, or place C# comments above the string). Double-check replacement counts and brace balance on very large code-behind files.

## 3. Safe Local SQL Testing (Always Rolled Back)
- Target local SQL instance: `<YOUR_SQL_SERVER>`, Database: `<YOUR_DATABASE>`. Always inspect the live table schema and column types before writing queries (for example, verify whether year/status columns are `tinyint`, `int`, or `varchar`).
- Pass `-I` to `sqlcmd` (`SET QUOTED_IDENTIFIER ON`) when testing `UPDATE`/`DELETE` mutations inside rolled-back transactions, because tables with filtered indexes or computed columns fail with `Msg 1934` under `sqlcmd`'s default `QUOTED_IDENTIFIER OFF`.
- Never run unguarded `UPDATE`, `DELETE`, `INSERT`, `MERGE`, or mutating `EXEC` statements on local/backup data. Wrap simulation queries in a rollback transaction:

```sql
SET NOCOUNT ON;
BEGIN TRAN;
-- Run verification SELECT / EXEC / test UPDATE here
ROLLBACK TRAN;
```

- **Idempotent Stored Procedure Deployments:** Prefer `IF OBJECT_ID('dbo.ProcName','P') IS NULL EXEC('CREATE PROCEDURE dbo.ProcName AS BEGIN SET NOCOUNT ON; END'); GO ALTER PROCEDURE dbo.ProcName ...` over `DROP PROCEDURE` so existing production `GRANT EXECUTE` permissions are preserved.

## 4. Optional Automated Hooks
You can wire `hooks/hooks.json` in your `.agents/` directory to run:
- `pretool-sql-guard.ps1` (`PreToolUse` on `run_command`) — prompts for confirmation when SQL mutations, `-i` script files, or non-metadata `EXEC` calls lack `ROLLBACK` / `SET NOEXEC ON`.
- `posttool-webforms-check.ps1` (`PostToolUse` on `edit_file|write_file`) — immediately flags invalid ASPX comments, C# 6+ syntax (including inline `out` declarations without false-positiving on C# 5.0 method signatures), accidental C# `//` comments inside verbatim `@"..."` SQL strings, and curly-brace mismatches.
