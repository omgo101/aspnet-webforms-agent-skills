# AGENTS.md — ASP.NET 4.5 WebForms Starter Template

Copy this file to `AGENTS.md` in your project root and replace the `<...>` placeholders.

## Workspace Snapshot & Verification

- **Stack:** ASP.NET WebForms Web Site, targeting **.NET Framework 4.5** and **C# 5.0**.
- **Layout:** WebForms pages (`*.aspx` / `*.aspx.cs`) and master pages (`*.master`); shared helpers in `App_Code/`; user controls in `Controls/`; client assets in `css/`, `js/`.
- **Local Database:** SQL Server `<YOUR_SQL_SERVER>`, database `<YOUR_DATABASE>` (Windows Integrated Security or local dev credentials — never commit secrets).
- **Build Check (fresh temp output folder each run):**
  ```powershell
  $outDir = "C:\Windows\Temp\WebFormsBuild_" + (Get-Date -Format "yyyyMMdd_HHmmss")
  C:\Windows\Microsoft.NET\Framework64\v4.0.30319\aspnet_compiler.exe -v / -p "<PATH_TO_YOUR_WEBFORMS_SITE>" -u -f $outDir
  ```
  Omit `-u` when verifying `.aspx` / `.master` / `.ascx` markup edits so inline `<% ... %>` blocks are compiled too. Check `$LASTEXITCODE -eq 0`.
- **Safe Local SQL Testing:** Use `sqlcmd -I` (`QUOTED_IDENTIFIER ON` — required for tables with filtered indexes/computed columns) and wrap any write/simulation test in `BEGIN TRAN; ... ROLLBACK TRAN;`.
- **Optional `.agents/` Helpers:** `.agents/skills/*` (`webforms-build-and-sql-verify`, `webforms-debug-and-deploy`, `webforms-ui-craft`), `.agents/agents/*` (`sql-inspector`, `webforms-auditor`), and `.agents/hooks.json` guard scripts.

## Core Engineering Rules

1. **Think Before Coding:** Inspect live source files and live SQL schemas before making assumptions or edits. Explain risks before implementing flawed requests.
2. **Live Code & Data Win:** Trust live `.aspx`/`.aspx.cs`/`App_Code/*.cs` files, live database schemas/procedures, and actual compiler/runtime output over documentation or assumptions from sibling pages.
3. **Keep Changes Minimal:** Reuse existing helpers and CSS/JS. Do not add unnecessary abstractions, dependencies, or unrelated refactors.
4. **No Unrequested Automation:** Do not add automatic submissions, approvals, deletions, status updates, notifications, redirects, or background jobs unless explicitly requested.
5. **Clear User Messages:** Confirm destructive actions. Show plain-English messages to users; never expose raw exceptions, stack traces, SQL text, passwords, or connection strings.
6. **Preserve Existing Contracts:** Do not rename control IDs, method signatures, query-string parameters, or DB schemas unless explicitly required. Check callers before changing shared files.
7. **Strict .NET 4.5 / C# 5.0 Compatibility:** Never use C# 6+ syntax (`$""`, `?.`, `??=`, `nameof()`, inline `out var`, pattern matching). Place ASPX `<%-- ... --%>` comments *outside* `<asp:...>` tags without nesting or stray spaces.
8. **Input Validation, Security & Error Handling:** Validate on the server, always parameterize SQL (`SqlParameter`), HTML-encode untrusted output, verify session/role and record ownership on protected actions, check affected row counts, use transactions for multi-step writes, and avoid empty `catch` blocks.
9. **Cross-Browser Safety:** Keep HTML, CSS, and ES5-compatible JavaScript consistent across Chrome, Edge, Firefox, and Safari on desktop and mobile.
10. **Stop Before Risky Mutations:** Never run unguarded SQL mutations (`UPDATE`, `DELETE`, `DROP`, `TRUNCATE`, `ALTER`, `INSERT`, `MERGE`), external `-i` scripts, or mutating stored procedures without explicit confirmation or a `BEGIN TRAN ... ROLLBACK TRAN` safeguard.
11. **Verify Before Reporting:** Run `aspnet_compiler.exe` (and rolled-back SQL checks when SQL is touched). End every task with: (a) a short summary of what changed, (b) what was built/tested and the exact result, and (c) an explicit statement of whether any SQL or database changes were made.

## Golden Workflow

**Understand First → Investigate → Plan → Implement Only What Is Necessary → Verify → Test.**
