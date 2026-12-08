---
name: sop-e2e-report-and-learn
description: Use when code implementation and diff reviews are complete and full-stack automated verification, release QA sign-off reports, PR preparation, or pitfall postmortems are needed.
---

# Dual-Track E2E Gate, Visual Sanity Check & Pre-PR Wrap-Up (Steps 8–10)

## Overview

Verifies the complete branch against isolated databases and dual AI/third-party tracks (plus local UI screenshot inspection when UI changed), completes all wrap-up artifacts bound to the final Code/Test Baseline SHA **before** opening the PR (reconciled Testing Matrix report, `README.md` sync, and high-signal git-log pitfall capture), and ensures zero code drift before merge.

## Step 8: Automated Verification Gates

Read commands from `.sop-profile.yaml` (or `AGENTS.md`/`README.md`) and run ALL applicable layers **after the final code edit**:

1. **Unit & Build Gates**: Run `backend_unit_test` and `frontend_unit_test`. Zero failures or skipped/relaxed assertions allowed.
2. **Track A · Deterministic Full-Stack E2E**: Execute against the isolated E2E database and isolated ports (never dev/prod DBs). When UI applies, enforce `390×844` mobile zero-overflow (`scrollWidth <= innerWidth`), `1280×800` / `<880px` desktop collapse, zero console errors, and zero unexpected 404/500 responses.
3. **Track B · Live Canary / Real Protocol Probe (Mandatory on External Protocol Changes)**: Track A mock passing does NOT guarantee compatibility with real external HTTP headers, multipart boundaries, or schema changes. Whenever the phase touched external LLM/ASR/payment/OSS client code or model versions, execute `e2e_track_b` (or a minimal real endpoint probe) and inspect server logs before claiming pass.
4. **Local UI Visual Sanity Check (Mandatory Whenever UI Changed — Decoupled from Full-Stack Backend)**:
   - **Diff-Overrides-Profile Rule**: Whenever the branch diff (including any companion frontend repo in multi-repo phases) adds or modifies `.vue`/`.tsx`/`.jsx`/`.html`/`.css`/`.scss` view files, browser visual screenshot verification is **mandatory**, overriding any stale `ui_viewports.enabled: false` in `.sop-profile.yaml`.
   - **No-Backend Fallback (Never Skip Visual Check)**: Do NOT couple browser rendering checks with full-stack DB/backend E2E in an all-or-nothing way. If the isolated full-stack backend cannot be started locally, immediately fall back to serving the built production bundle (`dist/`) over a local static server with contract-accurate Playwright route stubs, run headless Chromium at the target viewports (`1280×800` desktop / `390×844` mobile), enforce `scrollWidth <= innerWidth` and zero console/page errors, and visually inspect every key screenshot (via `read_file`) to catch compositor ghosting, text clipping, unintended third-party toolbars, stuck spinners, or broken CSS tokens. `Zero-Hiding` may mark only the live DB full-stack layer as pending—never use "no local backend" as an excuse to skip browser visual inspection.
   - Keep routine screenshots in gitignored local report directories; commit curated PNGs into repo docs ONLY on major UI milestones or explicit user request to prevent Git binary bloat.

## Step 9: Pre-PR Wrap-Up (Report, High-Signal Pitfalls & README Sync)

Complete ALL wrap-up docs in one clean `docs(...)` commit **before** entering Step 10 to open a PR:

1. **Matrix Reconciliation & Verification Report (`Code/Test Baseline SHA`)**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (`docs/templates/`) first for `e2e-report.md` (or `端到端UI自动化验证报告模板.md`); if absent, load `../../templates/e2e-report.md`.
   - Save to `<testing_dir>/YYYY-MM-DD-PhaseX-端到端UI自动化验证报告.md`.
   - Bind the **final Code/Test Baseline Commit SHA** on every pass row (subsequent pure `docs(...)` wrap-up commits do not trigger a SHA-chasing loop).
   - **Zero-Hiding Rule**: Cross-check every `TC-*` from the frozen Testing Matrix (or Section 3 embedded table in `轻量方案与实现计划.md` for `Express-Track`) into the report table (`✅ 通过` / `⬜ 真机人工待验` / `❌ 阻塞`). Never delete planned test cases to make coverage look 100%.
2. **Git-Log Pitfall Review (No Filler, Code First, Auto-Init)**:
   - Scan `git log` fix commits on the branch before opening PR (no separate scratchpad section needed)—skip trivial typos and only capture reusable, non-obvious traps.
   - If `<pitfalls_file>` does not exist yet when a reusable pitfall warrants recording, initialize it automatically using local `<templates_dir>` override if present, otherwise `../../templates/pitfalls-handbook.md`.
   - Lock machine-testable checks into automated tests first (so code enforces them forever without bloating prompt rules), append a structured 5-part entry (`落地日期` / `故障类型` / `问题现象` / `深层根因` / `终极防范与进化方案`) to `<pitfalls_file>`, and add a 1-line project guardrail to root `AGENTS.md` (or `ui_guardrails` in `.sop-profile.yaml`) ONLY when automated tests cannot enforce it.
   - **Upstream General Traps**: If a captured pitfall is framework/tooling-wide across projects (not domain-specific), note it to the user as a candidate to upstream into `engineering-sop-kit`.
3. **README Sync**: Update project `README.md` (architecture diagram, ER diagram, API checklist, env vars & changelog) and land one clean `docs(...)` wrap-up commit.

## Step 10: Clean Gate & Open PR

Verify protected files (`.env`, secrets) are untouched, working tree is clean, `git diff <Code_SHA>..HEAD` contains zero unverified production/test code drift, and—if any frontend UI view files changed—the verification report records a passing real-browser visual screenshot inspection (full-stack or `dist/` route-stub fallback); then push branch and open PR into `main` (write GitHub PR titles and descriptions in Chinese by default when creating/drafting PRs)—**never run local `git merge` into `main`** unless explicitly permitted by repo policy.

Finally, close out with a compact **Stage Handover Card** listing:
1. **Deliverables Manifest Table**: PR URL/branch, final Code/Test SHA, `E2E 验收报告`, updated `Plan Ledger`/`Matrix`/`README.md`/`pitfalls-handbook.md` with statuses (`✅ 已通过`/`✅ 已更新`/`⬜ 真机待人工`);
2. **Verification & Review Summary**: unit, Track A, Track B Canary, UI visual check & Pre-PR diff reviewer verdicts (`PASS`);
3. **Manual Verification Checklist / Gaps**: explicit list of any non-automated manual checks remaining;
4. **Loop Position**: `Step 8～10 (E2E + Wrap-Up + PR) 完成 ──▶ 等待人工 PR 合入与发版`.
