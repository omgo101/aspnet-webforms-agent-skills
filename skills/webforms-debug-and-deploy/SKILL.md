---
name: webforms-debug-and-deploy
description: >-
  Reference workflow for root-cause debugging, no-shortcut verification gates,
  and live IIS/SQL Server deployment checklists on ASP.NET 4.5 WebForms
  applications. Activate when diagnosing tricky bugs, modifying high-risk flows
  (payments, approvals, status transitions, shared dashboards), or preparing a
  release for a live server.
---

# WebForms Debug, Verify & Live Deploy Workflow

> **Note — Reference Helper Only:**
> Always inspect live `.aspx`/`.aspx.cs`, `App_Code/*.cs`, and live SQL Server schemas/stored procedures directly. Live code and live data always win over notes or assumptions from sibling pages.

Use this guide when debugging stubborn defects, touching high-risk workflows, or handing off changes for live IIS / SQL Server deployment.

## 1. Root-Cause Debugging Loop (Stop-the-Line)
1. **Reproduce & Capture:** Note the exact page, logged-in role, inputs, filter selections, and observed error or SQL behavior.
   - If `OnClientClick="return confirm(...)"` buttons silently show no popup, spinner, or postback, test in a fresh tab / Private Window / alternate browser first (browser dialog suppression makes `confirm()` return `false` silently).
2. **Localize:** Inspect the live `.aspx`/`.aspx.cs`, shared helpers, and live SQL schema/SP definitions directly. Never copy assumptions from another module or page.
3. **Isolate Root Cause:** Pinpoint the exact failing condition, query, `UpdatePanel` postback, or permission check. **Stop-the-line rule:** if a fix fails, do not stack speculative patches—stop and re-diagnose from the real output.
4. **Minimal Targeted Fix:** Apply the smallest safe change that fixes the root cause while preserving existing control IDs, method signatures, and business workflows.
5. **Sibling & Regression Check:** Check every other role or page sharing the same user control, `UpdatePanel`, master page, or stored procedure to confirm nothing else broke.

## 2. No-Shortcuts Verification Gate
Do not rationalize away verification steps:

| Common Shortcut | Required Evidence Instead |
| --- | --- |
| "Tiny 1-line edit — skip build" | Run `aspnet_compiler.exe` to a fresh temp folder (omit `-u` for `.aspx`/`.master`/`.ascx` markup edits). |
| "SQL looks obvious — skip rollback test" | Verify against the live schema inside `BEGIN TRAN; ... ROLLBACK TRAN;` using `sqlcmd -I`. |
| "Fixed one page — assume siblings still work" | Inspect shared dashboards/SPs and verify sibling modules are unaffected. |
| "Shared modal/JS works on a standalone test page — ship it" | Also test inside a tall `height: 100%` iframe (top and scrolled) plus `UpdatePanel` postbacks, and bump `?v=...` on `.master` script tags. |
| "High-risk flow (payments, approvals, calculations, status changes, bulk updates) — quick skim is enough" | Run a fresh-eyes read-only review via `webforms-auditor` before finishing. |

## 3. Live IIS & SQL Server Deployment Checklist
Include a concise handoff block whenever a fix is ready for production:

- **Exact File Copy List:** List only the modified `.aspx`, `.aspx.cs`, `.ascx`, `.master`, `App_Code/*.cs`, and CSS/JS files. Confirm zero temp, backup, or unrelated files are included.
- **Live vs. Backup Drift Check:** If live screenshots or server files show newer UI elements or assets absent from your local copy, merge only your exact changed lines into the live files rather than blindly overwriting `.aspx` or `.master` files.
- **`Web.config` Safety Check:** Confirm no local SQL connection strings, `debug="true"`, or local developer file paths were added or left behind.
- **SQL Release Package:**
  - If DB changes exist, provide: (a) an idempotent deploy script, (b) a backup/rollback script, and (c) exact deploy order (DB first vs. IIS files first).
  - If no DB changes exist, state explicitly: **"No SQL/DB changes."**
- **Post-Deploy Smoke Test:** Give a short manual check per affected user role covering:
  - Login and role/ownership guard (no cross-role or cross-user access)
  - Core form submissions and `UpdatePanel` postbacks
  - File uploads/downloads (if touched)
  - Status/count updates and displayed messages
