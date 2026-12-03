---
name: sop-navigator
description: Use when starting a 0-to-1 project, planning or integrating an incremental endpoint/feature/UI (Express-Track), designing a phase, refactoring architecture, onboarding a repository to the SOP, or determining the next gate.
---

# Engineering SOP Navigator

## Overview

Unified facade for the complete L1-to-Release AI software engineering closed-loop SOP (`0A L1 PRD -> 0B L2 Arch/Prototype -> 1E Express OR 1..4 Fast-Track Spec+Plan+QA -> 5..7 ATDD/TDD+Pulse Review -> 8..10 Dual-Track E2E (+ UI Check) + Pre-PR Wrap-Up + PR`), with automatic Express / Fast / Full adaptive routing.

```text
[Full-Track (0->1 / Major Refactor)]
0A. L1 PRD ─▶ prd-challenger Review ─▶ [Sign-Off]
   │
   ▼
0B. L2 System Arch (+ Storyboard Prototype) ─▶ Architect(Mode A) Review ─▶ [Sign-Off]
   │
   ├──▶ [Express-Track: 0 DDL + Reused Auth/Gateway/Signing + <= 8 core files (< 600 LOC)]
   │     1E. Spec-Express (L3+L4+Matrix 3-in-1, <= 200 lines) ─▶ Parallel Dev || QA Review ─▶ [Single Sign-Off] ──┐
   │                                                                                                       │
   └──▶ [Fast-Track: Standard/High-Compliance existing baseline]                                           │
         1. L3 Spec (Lite/Full) ─▶ 2. Architect(Mode B) Review ─▶ [Sign-Off]                               │
            │                                                                                              │
            ▼                                                                                              │
         3. Plan + QA Matrix ─▶ 4. Parallel Review (Dev || QA) ─▶ [Sign-Off] ──────────────────────────────┤
                                                                                                           ▼
                                                5. ATDD/TDD Coding ─▶ 6. Pulse/Pre-PR Diff Review ─▶ 7. Fix Loop
                                                   │
                                                   ▼
                                                8. Unit Tests + Dual E2E (+ UI Check) ─▶ 9. Report(Code SHA) + Pitfalls + README ─▶ 10. Clean Gate & PR
```

## Quick Setup for New Repositories

1. Locate this kit root cleanly (even through symlinks) via realpath of this skill directory (`../../templates/` and `../../reviewers/`).
2. Inspect `.sop-profile.yaml` and optional project `AGENTS.md` (plus `CLAUDE.md` if present).
3. Initialize `.sop-profile.yaml` from `../../templates/project-sop.template.yaml` so stack commands, `e2e_database`, and `ui_guardrails` are explicit. Keep project `docs/templates/` optional (**per-file local-first override**: use local file when present, automatically fall back to `../../templates/` when absent—never bulk-copy unmodified kit templates).
4. If no project constitution exists, create a thin root `AGENTS.md` (`30～50` lines containing **ONLY** project build/test commands + domain/UI non-negotiables—zero duplicated generic SOP text) plus a 1-line `CLAUDE.md` containing `@AGENTS.md` so Antigravity, Claude Code, Codex, and Cursor read one single source of truth.
5. Adopt the unified `docs/` layering & `YYYY-MM-DD-中文名.md` naming taxonomy (project custom templates in `docs/templates/` omit the date prefix):
   - `docs/design/` (`product/`, `architecture/`, `ai/`, `integration/`), `docs/phases/`, `docs/testing/`, `docs/guides/`, `docs/reports/`, `docs/assets/` (`prototypes/`, `screenshots/`), `docs/data/`, `docs/templates/`.

## Phase Routing Table

| Current Project State | Next Skill to Load | Blocking Gate Before Moving On |
|---|---|---|
| New 0-to-1 project, major baseline change, or L1 PRD / L2 Arch / storyboard prototype missing | `sop-prd-and-arch` | Isolated `prd-challenger` / `architect (Mode A)` reviews + **explicit user approval** |
| L1/L2 ready, **0 DDL + reused auth/gateway/signing infra + `<= 8` core files (`< 600` LOC)** and **not** a breaking API / core state-machine / un-idempotent external write | `sop-spec-and-review` (`Express-Track`: `../../templates/spec-express.md`) | Parallel Dev (`../../reviewers/senior-dev.md`) + QA (`../../reviewers/qa-sdet.md`) reviews + **1 user sign-off straight to TDD** |
| L1/L2 ready (Fast-Track standard/high-compliance); phase Spec/API/DDL not frozen | `sop-spec-and-review` (`Lite` / `Full`) | `spec-lite` or `spec-full` chosen + `architect (Mode B)` review + **explicit user approval** |
| Standard Spec approved (not Express); Plan+Ledger or Testing Matrix missing | `sop-plan-and-qa-matrix` | Parallel Dev + QA isolated reviews + **explicit user approval** |
| Plan & Matrix approved; coding on feature branch | `sop-tdd-and-pulse-review` | Red->Green->Refactor + Pre-PR `PASS` + matrix P0/P1 check |
| Code complete & reviewed; ready for E2E / release / postmortem | `sop-e2e-report-and-learn` | Full tests + E2E (+ UI check) + Pre-PR report/README/pitfalls bound to Code SHA |
| Auditing someone else's branch/MR/PR diff before production release (with or without .sop-profile.yaml) | `sop-mr-release-audit` | Zero-trust two-dot/three-dot preflight + 4-lens (Dev/Arch/QA/SRE) Go/No-Go report |

## Non-Negotiable Guardrails

- Never start writing production feature code from a design/planning request until the required upstream Spec and Plan+Matrix gates have explicit user confirmation (vague replies like "ok/嗯/你看着办" do not waive multi-option tradeoffs).
- Read-only diagnosis first when investigating reported bugs/screenshots before proposing edits.
- Never merge directly into `main`/`master` locally when PR workflow is configured; never overwrite `.env`, secrets, or dev/prod databases.
- Review cycles are capped at **1 automatic fix round** per gate before escalating remaining tradeoffs to the user.
