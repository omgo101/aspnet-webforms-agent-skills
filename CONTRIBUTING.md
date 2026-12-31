# Contributing

Thank you for helping improve **ASP.NET 4.5 WebForms Agent Skills**! Contributions from developers maintaining legacy `.NET Framework 4.5` / C# 5.0 WebForms and SQL Server applications are very welcome.

## How to Contribute

1. **Fork and create a branch** for your change (one focused skill, hook fix, or rule improvement per pull request).
2. **Keep everything generic and sanitized.** Never include proprietary table names, internal hostnames, private server names, local file paths, credentials, connection strings, or client/organization details. Use clear placeholders such as `<YOUR_SQL_SERVER>`, `<YOUR_DATABASE>`, and `<PATH_TO_YOUR_WEBFORMS_SITE>`.
3. **Target .NET Framework 4.5 & C# 5.0 strictly.** Do not introduce C# 6+ syntax (`$""`, `?.`, `??=`, `nameof()`, inline `out var`) in examples or advice unless explicitly flagging it as unsupported.
4. **Keep skills concise and actionable.** Prefer short checklists, tables, and concrete verification commands over long prose.
5. **Test any edited PowerShell hook scripts.**
   - Verify PowerShell syntax with `[System.Management.Automation.Language.Parser]::ParseFile(...)` (zero parse errors).
   - Verify `hooks/hooks.json` is valid JSON (`ConvertFrom-Json`).
   - Test both positive (flagged) and negative (allowed) sample payloads before opening a PR.

## Good Ideas for PRs

- Additional WebForms / `ViewState` / `UpdatePanel` / `GridView` debugging pitfalls
- Stronger false-positive-free regex checks for C# 5.0 or ASPX markup in `posttool-webforms-check.ps1`
- Better SQL safety checks in `pretool-sql-guard.ps1`
- IIS deployment and rollback tips for classic Web Site or Web Application projects
