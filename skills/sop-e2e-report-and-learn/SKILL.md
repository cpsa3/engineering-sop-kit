---
name: sop-e2e-report-and-learn
description: Use when code implementation and diff reviews are complete and full-stack automated verification, release QA sign-off reports, PR preparation, or pitfall postmortems are needed.
---

# Dual-Track E2E Gate, Matrix Sign-Off & Pitfall Capture (Steps 8–10)

## Overview

Verifies the complete branch against isolated databases and dual AI/third-party tracks, reconciles 100% of frozen Testing Matrix items into a commit-bound verification report, prepares PR merge cleanly, and institutionalizes every bug pattern into the two-tier pitfall catalog.

## Step 8: Automated Verification Gates

Read commands from `.sop-profile.yaml` (or `CLAUDE.md`/`README.md`) and run ALL applicable layers **after the final code edit**:

1. **Unit & Build Gates**: Run `backend_unit_test` and `frontend_unit_test`. Zero failures or skipped/relaxed assertions allowed.
2. **Track A · Deterministic Full-Stack E2E**: Execute against the isolated E2E database and isolated ports (never dev/prod DBs). When UI applies, enforce `390×844` mobile zero-overflow (`scrollWidth <= innerWidth`), `1280×800` / `<880px` desktop collapse, zero console errors, and zero unexpected 404/500 responses.
3. **Track B · Live Canary / Real Protocol Probe (Mandatory on External Protocol Changes)**: Track A mock passing does NOT guarantee compatibility with real external HTTP headers, multipart boundaries, or schema changes. Whenever the phase touched external LLM/ASR/payment/OSS client code or model versions, execute `e2e_track_b` (or a minimal real endpoint probe) and inspect server logs before claiming pass.

## Step 9: Matrix Reconciliation & Verification Report

- Use local `docs/templates/` if present, otherwise `../../templates/e2e-report.md`.
- Save to `<testing_dir>/YYYY-MM-DD-PhaseX-端到端UI自动化验证报告.md`.
- Bind the exact final **Commit SHA** on every pass row.
- **Zero-Hiding Rule**: Cross-check every `TC-*` from the frozen Testing Matrix into the report table (`✅ 通过` / `⬜ 真机人工待验` / `❌ 阻塞`). Never delete planned test cases to make coverage look 100%.

## Step 10: PR Preparation & Two-Tier Pitfall Learning

1. **Clean Workspace & PR**: Verify protected files (`.env`, secrets) are untouched and working tree is clean. Open PR into `main`—**never run local `git merge` into `main`** unless explicitly permitted by repo policy.
2. **Two-Tier Pitfall Capture**: If significant bugs or misjudgments surfaced during development, E2E, or review:
   - Append a structured 5-part entry (`落地日期` / `故障类型` / `问题现象` / `深层根因` / `终极防范与进化方案`) using `../../templates/pitfalls-handbook.md` to `<pitfalls_file>`.
   - Distill only high-signal 1-line guardrails into `CLAUDE.md` / `AGENTS.md` to prevent top-level rule bloat.
   - Update project `README.md` (index links, diagrams, commands, changelog).
