---
name: sop-tdd-and-pulse-review
description: Use when implementing approved SOP tasks on your own feature branch via ATDD/TDD or hitting in-loop cross-boundary, high-risk, volume, or pre-PR self-review checkpoints against a frozen Spec and Testing Matrix.
---

# ATDD/TDD Coding & Adaptive Pulse Diff Review (Steps 5–7)

## Overview

Combines Acceptance Test-Driven Development (against the frozen Testing Matrix) with atomic TDD Red->Green->Refactor commits and milestone-driven fresh-context diff audits that verify both code safety and bidirectional test coverage.

## Branch, Bug-Fix & TDD Discipline

1. **Feature Branch Only**: Branch from `main` using the project's naming rule (e.g., `feature/phaseX-<slug>`). Never commit directly to `main`.
2. **Read-Only Diagnosis First & User-Concept Communication**: If a bug, screenshot, or user failure report arrives mid-phase, perform **read-only diagnosis first** (check `<pitfalls_file>` if present for known root causes, inspect logs, run minimal reproducible API/protocol probes, explain root causes using user-facing UI/business concepts rather than internal library coordinates or debug noise) before editing implementation code; then still write the Red test first.
3. **ATDD + TDD Loop per Task (Zero Mock Abuse / Zero Untested Fallback)**:
   - Look up mapped `TC-*` IDs in the frozen Testing Matrix (for `Express-Track` phases, read Section 3 `内嵌核心测试核销简表` inside `YYYY-MM-DD-PhaseX-轻量方案与实现计划.md`).
   - **Red**: Write the failing test(s) first and verify failure is caused by missing behavior (not syntax/import errors). One test verifies **one behavior**, preferring real objects (mock only when strictly necessary) across normal, boundary, and error paths.
   - **Green**: Implement minimal clean production code to pass.
   - **Refactor**: Remove duplication while keeping tests green.
   - **Strictly Forbidden**: Writing implementation before tests, claiming "I tested it manually" in place of automated assertions, or leaving untested fallback dead code.
   - Commit atomically and update the Plan ledger (`✅ 已完成`, Commit SHA) and Testing Matrix / embedded test table (`对应实现位置`).
4. **Dev Server & File-Safety Hygiene**: Always launch local dev stacks via `.sop-profile.yaml` `commands.dev_start` (`set -a` loading `.env`, restart after `.env` edits); before overwriting or deleting any file, inspect its existence/content with an absolute path and back up credentials/configs (`cp .env .env.bak.$(date +%Y%m%d-%H%M%S)`); always use absolute paths across directories instead of assuming shell `cwd`.

## Adaptive Pulse Review Gate (Steps 6–7)

Do NOT stop for heavy review after trivial single tasks, EXCEPT automatically dispatch a **zero-history read-only isolated reviewer** immediately after committing whenever ANY of these 4 triggers hit:

1. **Boundary Switch**: Backend/engine contract tasks finish before starting frontend/consumer tasks.
2. **High-Risk Domain**: Changes touch auth, RBAC, multi-tenant isolation (BOLA), concurrency/async context, idempotency locks, crypto/signing, external HTTP/multipart serialization, or bulk file imports.
3. **Volume Cap**: More than approximately 30 files or 1500 lines changed since the last reviewed commit SHA.
4. **Mandatory Pre-PR Closure**: All tasks are complete and unit tests pass, right before entering full E2E verification (`sop-e2e-report-and-learn`).

### Reviewer Payload & Fix Loop

- Read `../../reviewers/fresh-context-diff.md` and inline its checklist into the subagent prompt when running in workspace-restricted sandboxes. Feed ONLY: `.sop-profile.yaml` (including `ui_guardrails`) + optional root `AGENTS.md` (or `CLAUDE.md` if present) + Phase Spec (or `轻量方案与实现计划.md` for `Express-Track`) + frozen Testing Matrix (if separate) + `git diff <last_reviewed_sha>..HEAD`. Never pass coding/debugging chat history.
- Require the reviewer to run the **Matrix P0/P1 Bidirectional Check** (proving pre-agreed assertions were actually implemented and not silently weakened).
- Clear every P0 and P1 issue with regression tests (1 fix+recheck round max; advance `<last_reviewed_sha>` only on `PASS`).
