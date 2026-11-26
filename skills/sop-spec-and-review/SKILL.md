---
name: sop-spec-and-review
description: Use when planning or integrating an incremental endpoint/UI (Express-Track: 0 DDL + reused infra), designing a phase specification, database schema, or cross-service API contract before coding.
---

# Phase Spec Authoring & Isolated Architect Review (Steps 1–2)

## Overview

Freezes phase scope, architecture boundaries, executable schemas, exact API/DTO contracts, dynamic rollback switches, and 4-layer degradation rules BEFORE implementation tasks are decomposed, choosing between Agile Lite and High-Compliance Full editions and challenging them via a zero-history architect subagent.

## Edition Selection Rule (Express vs Lite vs Full)

- **Spec-Express (`../../templates/spec-express.md`)**: Default for small incremental work — **0 DDL migrations + reusing existing auth/gateway/signing infrastructure + `<= 8` core implementation files (`< 600` net business LOC)**. **Negative Guard (MUST escalate to `Spec-Lite`/`Spec-Full` even if `<= 8` files)**: breaking public API changes, core billing/state-machine refactors, or new non-idempotent external write operations. Merges Delta Spec + Plan/Ledger + Embedded Parameterized Test Table into ONE `<= 200`-line file, runs **1 parallel gate** (`../../reviewers/senior-dev.md` + `../../reviewers/qa-sdet.md`), and requires only **1 user sign-off** straight to `sop-tdd-and-pulse-review`!
- **Spec-Lite (`../../templates/spec-lite.md`)**: Default for standard self-contained phases (`1～2` new tables, multiple endpoints, or `600～2000` LOC without brand-new cryptographic infrastructure).
- **Spec-Full (`../../templates/spec-full.md`)**: Strictly for **first-time `0->1` implementation** of cryptographic signing/encryption (`SM2/SM3/HMAC`) with new signer builders, complex/destructive DDL migrations, shadow-mode dual runs, heavy multi-strategy decorators, or `> 15` core files. **Reusing an existing signer/gateway client for 1～2 new endpoints uses `Express` or `Lite`, NOT `Spec-Full`!**

## Workflow

1. **Read Project Baseline**: Inspect `.sop-profile.yaml`, optional root `AGENTS.md` (or `CLAUDE.md` if present), upstream L1 PRD / L2 Architecture docs, and existing UI tokens or reference modules.
2. **Clarify Ambiguities First**: If target behavior, tenant isolation, failure handling, or multi-option architecture tradeoffs are unclear, ask crisp multiple-choice questions before drafting.
3. **Draft the Phase Spec (Human-First + Delta-Only)**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (`docs/templates/`) first for `spec-express.md` / `spec-lite.md` / `spec-full.md` (or Chinese equivalent); if absent, load `../../templates/spec-express.md`, `../../templates/spec-lite.md`, or `../../templates/spec-full.md`.
   - Save Express docs to `<phases_dir>/<phase-dir>/YYYY-MM-DD-PhaseX-轻量方案与实现计划.md` and Lite/Full Specs to `<phases_dir>/<phase-dir>/YYYY-MM-DD-PhaseX-<name>技术方案.md`.
   - **30s Executive TL;DR First**: Put the **30秒人类拍板摘要卡** (Scale Thermometer: estimated business files/LOC, DDL count, legacy impact; 3-sentence core approach; Top 3 traps; upfront tradeoffs) at the very top so the user never hunts through 600 lines.
   - **Reference-Over-Copy (Delta-Only)**: When an authoritative upstream interface spec, OpenAPI doc, or codebase SSOT enum already exists, **NEVER copy-paste whole field dictionaries or long beautified JSON examples into the doc**. Cite the exact upstream path/section + author only the **local Delta Table** + compact `1`-line Test Vector / TS types inside `<details><summary>...</summary>...</details>`.
   - **L3 vs L4 Purity (`Lite`/`Full` ONLY)**: Keep physical file paths, Task breakdowns, and framework coding internals strictly out of `Spec-Lite`/`Spec-Full` (they belong to `Plan`). In `Spec-Express`, keep all sections unified in one `<= 200`-line file without duplication.
4. **Markdown & Mermaid Self-Audit (Before Submitting for Review)**:
   - Replace multiple half-width `~` inside the same paragraph/table row with full-width `～` so GFM does not render strikethrough spans.
   - Wrap Mermaid node labels containing `()`, `/`, or spaces in double quotes `"..."`; in ER diagrams never place `}` on the left side of relationship lines and write attributes strictly as `<type> <name> [<key>]`.
   - Clear all `{...}` template placeholders and ensure no sections were folded with ellipses (`...`).
5. **Dispatch Isolated Review (1 Round Cap · Workspace-Sandbox Safe)**:
   - **Sandbox Rule**: If read-only subagents are restricted to the current repository workspace, the parent agent MUST read the target reviewer checklist (`../../reviewers/architect.md`, `../../reviewers/senior-dev.md`, or `../../reviewers/qa-sdet.md`) and any referenced external upstream spec excerpts and inline them directly into the subagent prompt, passing ONLY in-workspace file paths to the subagent.
   - **For `Spec-Lite` / `Spec-Full`**: Spawn a **read-only subagent with zero prior drafting history**, feeding ONLY `.sop-profile.yaml`, optional `AGENTS.md`/`CLAUDE.md`, upstream L1/L2 + cited upstream contracts, drafted Spec, and `../../reviewers/architect.md` (**Mode B**).
   - **For `Spec-Express`**: Launch **two zero-history read-only subagents in parallel** (`../../reviewers/senior-dev.md` + `../../reviewers/qa-sdet.md`), verifying exact symbol paths, framework traps, Delta-Only fidelity, and parameterized test assertions in 1 combined gate.
6. **Remediate Objective P0/P1 Findings & Stage Handover Report**:
   - Fix clear P0/P1 defects (1 round max).
   - Output a compact **Stage Handover Card** (do not re-paste document prose):
     1) **Deliverables Manifest Table**: all produced/updated files (`轻量方案与实现计划` or `L3 技术方案`, `.sop-profile.yaml` if initialized, `docs/README.md`) with role, clickable path link, Scale Thermometer 1-line summary, and status (`🟡 待拍板`);
     2) **Review & Gate Conclusion**: isolated reviewer verdict(s) (`architect Mode B` or `senior-dev || qa-sdet`), resolved P0/P1 items & Markdown self-audit status;
     3) **Key Tradeoffs**: `<= 3` explicit tradeoffs awaiting sign-off (or "无待决分歧");
     4) **Loop Position**: for `Lite`/`Full`, `Step 1～2 (L3 Spec) ──▶ Step 3～4 (sop-plan-and-qa-matrix)`; for `Express`, `Step 1E (Express 三合一) ──▶ Confirm to proceed straight to Step 5 (sop-tdd-and-pulse-review)`.
   - **HARD STOP** until explicit user approval.

## Common Mistakes

- Letting the same conversation context "review its own spec" (confirmation bias).
- Leaving DDL unverified against in-memory/test databases or omitting dynamic fallback switches / Test Vectors for external auth/signing APIs.
- Polluting the L3 Spec with physical file-change tables or framework coding internals (`Plan` domain) instead of keeping Spec focused on architecture boundaries, domain rules, schema, and API contracts.
- Shipping unquoted Mermaid parentheses or half-width `~` numeric ranges in Markdown tables.
