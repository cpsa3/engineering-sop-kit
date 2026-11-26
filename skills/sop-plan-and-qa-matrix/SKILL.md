---
name: sop-plan-and-qa-matrix
description: Use when a phase technical specification is approved and implementation tasks, TDD milestones, and test coverage plans need to be frozen before branching or coding.
---

# Plan + Ledger & Shift-Left Testing Matrix (Steps 3–4)

## Overview

Prevents after-the-fact "code-driven test writing" by freezing BOTH the TDD execution ledger AND the tiered Acceptance Testing Matrix in parallel before feature branching starts, audited simultaneously by independent Senior Dev and QA/SDET reviewers.

## Workflow

> **Express-Track Shortcut**: If the phase already used `Spec-Express` (`../../templates/spec-express.md`) and obtained its parallel Dev + QA review sign-off and user approval, **skip this skill completely** and proceed directly to `sop-tdd-and-pulse-review`.

1. **Read Pitfalls History First (Flywheel Read Hook)**: If `<pitfalls_file>` (from `.sop-profile.yaml`, e.g., `docs/guides/pitfalls-handbook.md`) exists, scan its case titles and `终极防范与进化方案` first so known project traps and framework edge cases are incorporated directly into the Plan guardrails and Testing Matrix assertions.
2. **Draft Plan + Execution Ledger (Merged Single Artifact)**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (`docs/templates/`) first for `plan-ledger.md` (or `阶段功能实现计划模板.md`); if absent, load `../../templates/plan-ledger.md`.
   - Save to `<phases_dir>/<phase-dir>/YYYY-MM-DD-PhaseX-功能实现计划.md`.
   - Include the top **30秒人类拍板摘要卡** (business files/LOC estimate, DDL count, top 3 pitfalls). Merge task breakdown (`Files` / `Implementation Guardrails` / `Step` / `Test Cases` / `Commit`), live status table (`⬜ 待办` / `🔄 进行中` / `✅ 已完成` + Commit SHA + `TC-ID` mapping), compile checkpoints, and Exit Checklist into one file—never maintain separate duplicate trackers.
   - **Reference-Over-Copy**: `Plan` is the **sole owner** of physical file paths (`Create / Modify / Test`) and framework/runtime coding traps—do not duplicate L3 contract dictionaries/JSON payloads into Plan or push physical file tables back into L3 Spec.
3. **Draft Shift-Left Testing Matrix (`ATDD` + Testing Pyramid + Parameterized Folding)**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (`docs/templates/`) first for `testing-matrix.md` (or `阶段测试用例矩阵模板.md`); if absent, load `../../templates/testing-matrix.md`.
   - Save to `<testing_dir>/YYYY-MM-DD-PhaseX-测试用例矩阵.md`.
   - **Parameterized Folding Rule**: Fold homogeneous enum allowlists, boundary field validations, and multi-code HTTP/error translations into **1 parameterized `TC-*` row** (`@ParameterizedTest` / `it.each`) instead of unrolling 20～30 repetitive boilerplate rows. Focus the `8～15` high-signal matrix rows on state machines, BOLA, silent failures (loading skeletons / empty / null / 0-byte streams), `AbortController` concurrency guards, dual-viewport E2E (`390×844` / `1280×800`), and Track B Canary probes.
   - Ensure required mock branches, protocol probes (`E2E-TrackB`), and fixture files are scheduled explicitly as tasks in the Plan.
4. **Markdown Self-Audit**:
   - Check both documents for half-width `~` collision (use full-width `～` for ranges) and Mermaid double quotes.
5. **Dispatch Parallel Dual-Perspective Isolated Reviews (1 Round Cap · Sandbox Safe)**:
   - If read-only subagents are restricted to the current workspace, read `../../reviewers/senior-dev.md` / `../../reviewers/qa-sdet.md` (and any external contract excerpts) first and inline them in each subagent prompt; pass only in-workspace file paths.
   - Launch **two read-only subagents in parallel** with zero drafting history:
     1. **4a · Senior Dev / TDD Reviewer**: feed `.sop-profile.yaml` + optional `AGENTS.md` + Spec + Plan + target source tree + `../../reviewers/senior-dev.md`.
     2. **4b · QA / SDET Reviewer**: feed `.sop-profile.yaml` + optional `AGENTS.md` + Spec + Testing Matrix + `../../reviewers/qa-sdet.md`.
6. **Resolve P0/P1 Findings & Stage Handover Report**:
   - Patch missed symbol paths, framework traps, shallow assertions, or missing degradation/auth/protocol test cases (1 round max). Keep code-level paths and framework traps strictly inside `Plan`; only touch upstream `Spec` if DB schema, API payloads, or business rules changed.
   - Output a compact **Stage Handover Card** (do not re-paste document prose):
     1) **Deliverables Manifest Table**: all produced/updated files (`L4 功能实现计划与台账`, `测试用例矩阵`, updated `L3 Spec` status & `docs/README.md`) with clickable path links, role, scope/count summary, and status (`🟢 已冻结` / `🟡 待确认冻结`);
     2) **Review & Gate Conclusion**: both `senior-dev` + `qa-sdet` verdicts, resolved P0/P1 findings & doc symbol/tilde scan result;
     3) **Key Tradeoffs / Preconditions**: any remaining open prerequisites (e.g., Live Canary readiness) or "无待决分歧";
     4) **Loop Position**: `Step 3～4 (Plan + QA Matrix) ──▶ Confirm to cut feature branch and start Step 5 (sop-tdd-and-pulse-review)`.
   - **HARD STOP**: Wait for explicit confirmation before opening the feature branch or editing source code.

## Common Mistakes

- Writing E2E scenarios only after coding finishes (causes confirmation bias and misses silent error states).
- Stuffing combinatorial unit validations into slow UI E2E instead of tiering them down to unit/integration tests.
- Hiding hardware or external-protocol testing limits until final release report time instead of classifying them upfront.
