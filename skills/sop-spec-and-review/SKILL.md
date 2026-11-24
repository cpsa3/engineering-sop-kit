---
name: sop-spec-and-review
description: Use when designing a new project phase, major feature specification, database schema, or cross-service API contract before breaking down implementation tasks or writing code.
---

# Phase Spec Authoring & Isolated Architect Review (Steps 1–2)

## Overview

Freezes phase scope, architecture boundaries, executable schemas, exact API/DTO contracts, dynamic rollback switches, and 4-layer degradation rules BEFORE implementation tasks are decomposed, choosing between Agile Lite and High-Compliance Full editions and challenging them via a zero-history architect subagent.

## Edition Selection Rule (Lite vs Full)

- **Spec-Lite (`../../templates/spec-lite.md`)**: Default for internal self-contained phases (1–2 week cadence, no complex cross-org cryptographic signing).
- **Spec-Full (`../../templates/spec-full.md`)**: Required when integrating across external platforms, implementing cryptographic signing/encryption (`SM2/SM3/HMAC`) with mandatory Test Vectors, shadow-mode rollouts, or heavy multi-strategy decorators.

## Workflow

1. **Read Project Baseline**: Inspect `.sop-profile.yaml`, optional root `AGENTS.md` (or `CLAUDE.md` if present), upstream L1 PRD / L2 Architecture docs, and existing UI tokens or reference modules.
2. **Clarify Ambiguities First**: If target behavior, tenant isolation, failure handling, or multi-option architecture tradeoffs are unclear, ask crisp multiple-choice questions before drafting.
3. **Draft the Phase Spec**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (`docs/templates/`) first for a custom `spec-lite.md` / `spec-full.md` (or Chinese equivalent); if absent, load `../../templates/spec-lite.md` or `../../templates/spec-full.md` (via resolved realpath).
   - Save to `<phases_dir>/<phase-dir>/YYYY-MM-DD-PhaseX-<name>技术方案.md`.
   - Must freeze **What & Contracts ONLY**: **In/Out-of-Scope**, **logical module boundaries** (no physical `.java`/`.vue` file lists), **executable DDL compatible with test DBs**, **SSOT enums**, **domain/scoring/KPI formulas**, **API DTOs & Test Vectors**, **dynamic fallback switches**, **4-layer degradation & rollback**, and **test/mock/fixture hooks**.
   - Keep physical file paths, Task breakdowns, and framework-level coding workarounds (`@Order`, Filter exception wiring, `REPEATABLE READ`, router/interceptor internals) strictly out of Spec—they belong exclusively to `Plan` (`sop-plan-and-qa-matrix`).
4. **Markdown & Mermaid Self-Audit (Before Submitting for Review)**:
   - Replace multiple half-width `~` inside the same paragraph/table row with full-width `～` so GFM does not render strikethrough spans.
   - Wrap Mermaid node labels containing `()`, `/`, or spaces in double quotes `"..."`; in ER diagrams never place `}` on the left side of relationship lines and write attributes strictly as `<type> <name> [<key>]`.
   - Clear all `{...}` template placeholders and ensure no sections were folded with ellipses (`...`).
5. **Dispatch Isolated Architect Review (Mode B · 1 Round Cap)**:
   - Spawn a **read-only subagent with zero prior drafting conversation history** using the runtime's native subagent mechanism.
   - Feed ONLY: `.sop-profile.yaml`, optional root `AGENTS.md` (or `CLAUDE.md`), upstream L1/L2 baselines, the drafted Spec path, and `../../reviewers/architect.md` (**Mode B**).
6. **Remediate Objective P0/P1 Findings & Escalate to User**:
   - Fix clear P0/P1 defects found by the architect reviewer (1 round max).
   - Present the user with: (a) Spec path, (b) Architect review summary, and (c) up to 3 explicit tradeoffs requiring user sign-off.
   - **HARD STOP**: Do NOT create `Plan` or write feature code until the user approves the Spec.

## Common Mistakes

- Letting the same conversation context "review its own spec" (confirmation bias).
- Leaving DDL unverified against in-memory/test databases or omitting dynamic fallback switches / Test Vectors for external auth/signing APIs.
- Polluting the L3 Spec with physical file-change tables or framework coding internals (`Plan` domain) instead of keeping Spec focused on architecture boundaries, domain rules, schema, and API contracts.
- Shipping unquoted Mermaid parentheses or half-width `~` numeric ranges in Markdown tables.
