---
name: sop-plan-and-qa-matrix
description: Use when a phase technical specification is approved and implementation tasks, TDD milestones, and test coverage plans need to be frozen before branching or coding.
---

# Plan + Ledger & Shift-Left Testing Matrix (Steps 3–4)

## Overview

Prevents after-the-fact "code-driven test writing" by freezing BOTH the TDD execution ledger AND the tiered Acceptance Testing Matrix in parallel before feature branching starts, audited simultaneously by independent Senior Dev and QA/SDET reviewers.

## Workflow

1. **Draft Plan + Execution Ledger (Merged Single Artifact)**:
   - Use project `docs/templates/` if present, otherwise `../../templates/plan-ledger.md`.
   - Save to `<phases_dir>/<phase-dir>/YYYY-MM-DD-PhaseX-功能实现计划.md`.
   - Merge task breakdown (`Files` / `Implementation Guardrails` / `Step` / `Test Cases` / `Commit`), live status table (`⬜ 待办` / `🔄 进行中` / `✅ 已完成` + Commit SHA + `TC-ID` mapping), compile checkpoints, and Exit Checklist into one file—never maintain separate duplicate trackers.
   - `Plan` is the **sole owner** of physical file paths (`Create / Modify / Test`) and framework/runtime coding traps—do not duplicate physical file tables back into the upstream L3 Spec.
2. **Draft Shift-Left Testing Matrix (`ATDD` + Testing Pyramid)**:
   - Use project `docs/templates/` if present, otherwise `../../templates/testing-matrix.md`.
   - Save to `<testing_dir>/YYYY-MM-DD-PhaseX-测试用例矩阵.md`.
   - Classify every `P0/P1/P2` scenario into explicit tiers (`BE单测`, `FE单测`, `E2E-TrackA`, `E2E-TrackB`, or `真机人工抽检`), specifying concrete Given-When-Then observable assertions (DB final state, HTTP code, exact UI feedback on silent empty responses / 0-byte streams, `390×844` zero horizontal overflow, console 0 error).
   - Ensure required mock branches, protocol probes (`E2E-TrackB`), and fixture files are scheduled explicitly as tasks in the Plan.
3. **Markdown Self-Audit**:
   - Check both documents for half-width `~` collision (use full-width `～` for ranges) and Mermaid double quotes.
4. **Dispatch Parallel Dual-Perspective Isolated Reviews (1 Round Cap)**:
   - Launch **two read-only subagents in parallel** with zero drafting history:
     1. **4a · Senior Dev / TDD Reviewer**: feed project rules + `.sop-profile.yaml` + Spec + Plan + target source tree + `../../reviewers/senior-dev.md`.
     2. **4b · QA / SDET Reviewer**: feed project rules + `.sop-profile.yaml` + Spec + Testing Matrix + `../../reviewers/qa-sdet.md`.
5. **Resolve P0/P1 Findings & Obtain User Sign-Off**:
   - Patch missed symbol paths, framework traps, shallow assertions, or missing degradation/auth/protocol test cases (1 round max). Keep code-level paths and framework traps strictly inside `Plan`; only touch upstream `Spec` if DB schema, API payloads, or business rules changed.
   - Report the frozen Plan, Testing Matrix, and both review summaries to the user.
   - **HARD STOP**: Wait for explicit confirmation before opening the feature branch or editing source code.

## Common Mistakes

- Writing E2E scenarios only after coding finishes (causes confirmation bias and misses silent error states).
- Stuffing combinatorial unit validations into slow UI E2E instead of tiering them down to unit/integration tests.
- Hiding hardware or external-protocol testing limits until final release report time instead of classifying them upfront.
