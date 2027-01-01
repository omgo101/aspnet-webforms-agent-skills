---
name: webforms-ui-craft
description: >-
  Practical UI/UX polish guidelines for ASP.NET 4.5 WebForms applications
  (Bootstrap, icon fonts, MasterPages, UpdatePanels, GridViews). Activate when
  building, redesigning, or polishing .aspx, .master, or CSS pages and
  dashboards.
---

# WebForms UI Craft & Polish Guide

Use this guide whenever creating, redesigning, or improving `.aspx`, `.master`, or `.css` pages in an ASP.NET WebForms app so UI changes look clean, trustworthy, modern, and stay 100% compatible with WebForms postbacks.

## 1. Visual Design Standards
- **Clear Hierarchy & Typography:** Use clean sans-serif sizing, clear page titles, subtle section headers, and comfortable line spacing so users scan forms and tables quickly.
- **Accessible Color & Contrast:** Maintain WCAG AA contrast (`>= 4.5:1` for body text) with a calm, cohesive primary palette (reuse existing theme colors rather than clashing gradients).
- **KPI Stat Cards & Summaries:** On dashboards, display key counts (e.g., Total / Pending / Approved / Rejected) in crisp, aligned cards with subtle borders, clear labels, and balanced padding.
- **Consistent Status Badges:** Use clear pill/label badges with high-contrast text (e.g., muted amber for Pending, green for Approved/Paid, red for Rejected, neutral slate for Draft).
- **Tables & GridViews:** Wrap wide `asp:GridView` controls in a responsive horizontal-scroll container (`overflow-x: auto`), keep headers visually distinct, right-align currency/numbers, and provide a friendly empty-state message.
- **Forms & Validation:** Align labels neatly above or beside inputs, keep required asterisks clear, place validation messages right next to the relevant control, and style primary vs. secondary buttons distinctly.
- **Print-Friendly Views:** Keep printable receipts and report views clean (hide navigation bars, buttons, and extra shadows under `@media print`).

## 2. ASP.NET WebForms & Cross-Browser Safety Rules
- **Never break server contracts:** Preserve existing control IDs, `ViewState`, `ClientIDMode`, validators, `CommandName`/`CommandArgument`, and `GridView` `FindControl(...)` bindings.
- **Re-bind JS after `UpdatePanel` partial postbacks:** Wrap client-side tooltip/table/plugin initialization inside `Sys.WebForms.PageRequestManager.getInstance().add_endRequest(...)` so widgets keep working after async postbacks.
- **Avoid CDN-only dependencies:** Reuse local stylesheets/scripts whenever the app runs on intranet or restricted networks.
- **No ASPX comment traps:** Keep `<%-- ... --%>` comments *outside* `<asp:...>` tags, with no stray spaces and no nested closers. Inside `<script>`, use `//` comments.
- **Cross-browser CSS/JS:** Use standard CSS flexbox/grid and ES5-safe JavaScript that behaves consistently across Chrome, Edge, Firefox, and Safari on both desktop and mobile widths.
- **Iframe-safe overlays & modals:** When views embed upload/detail pages inside tall `height: 100%` iframes, do not rely solely on `position: fixed; align-items: center;`. Compute the visible viewport center via `window.frameElement` / `window.top` (with a fallback to the clicked element's `getBoundingClientRect().top` for cross-origin iframes), clamp within iframe bounds, and allow `overflow-y: auto`.
- **Independent, fail-safe shared JS & cache busting:** Keep shared scripts loaded by `.master` pages dependency-free, wrap optional browser APIs (`sessionStorage`, `window.frameElement`, focus options) in `try/catch`, preserve existing `OnClientClick` attributes, and bump `?v=...` cache-bust query strings on `.master` script/style includes.

## 3. Visual Verification
- After editing `.aspx`, `.master`, or CSS/JS files, compile with `aspnet_compiler.exe` (omitting `-u` when checking markup) and verify every affected host layout live in a browser (standalone page, scrolled tall `height: 100%` iframe, and `UpdatePanel` partial postback) with zero JS console errors.
