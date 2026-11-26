---
name: sop-prd-and-arch
description: Use when starting a 0-to-1 project, defining product requirements (PRD), designing global system architecture with ADRs, or building full-flow storyboard UI prototypes before phase specs.
---

# Upstream L1 PRD, L2 System Architecture & Storyboard Prototype (Steps 0A–0B)

## Overview

Covers product discovery (L1 PRD) and global system architecture + full-flow HTML prototype (L2) inside the same closed-loop kit, replacing self-review confirmation bias with zero-history adversarial Maker-Checker reviews.

## When to Run vs Skip

- **Run (Full-Track)**: New 0-to-1 project, major new product line, multi-platform architecture refactor, or missing `PRD`/`Arch` baselines.
- **Skip (Fast-Track)**: Ongoing minor phases where L1 PRD and L2 Architecture already exist and remain unchanged—route straight to `sop-spec-and-review`.

## Step 0A: L1 Product Design (PRD) + Isolated `prd-challenger` Review

1. **Interactive Clarification**: Clarify user personas, H1–H3 success metrics, key rules, In/Out-of-Scope boundaries, and non-goals before drafting.
2. **Draft L1 PRD**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (default `docs/templates/`) first for `prd-mvp.md` (or `产品方案设计模板.md`); if absent, load `../../templates/prd-mvp.md` (via resolved realpath).
   - Save to `docs/design/product/YYYY-MM-DD-<project>-产品方案设计.md` (or path from `.sop-profile.yaml`).
   - **No-Shortcut Screen Rule**: Explicitly wireframe EVERY screen and modal in the flow (home, processing/async, result/HITL, edit modal, empty/no-match, quality error, success, history list & detail)—never abbreviate secondary or error screens.
3. **Markdown & Placeholder Self-Audit**: Clear all `{...}` placeholders, convert paragraph/table ranges to full-width `～`, double-quote Mermaid nodes containing `()` or `/`, verify zero ambiguous words (`尽快/适当/合理`).
4. **Dispatch Isolated PRD Review (1 Round Cap · Sandbox Safe)**:
   - Spawn a **read-only subagent with zero drafting history**. If restricted to workspace paths, read `../../reviewers/prd-challenger.md` first and inline it into the prompt; pass ONLY in-workspace file paths (`.sop-profile.yaml` + optional project `AGENTS.md`/`CLAUDE.md` + drafted PRD).
5. **Fix & Stage Handover Report**:
   - Patch objective P0/P1 ambiguities/missing screens (1 round max), then present a compact **Stage Handover Card** (do not re-paste prose):
     1) **Deliverables Manifest Table**: artifact role, clickable file link (`PRD`), 1-line summary, status (`🟡 待拍板`);
     2) **Review & Gate Conclusion**: `prd-challenger` verdict + resolved P0/P1 findings;
     3) **Key Tradeoffs**: `<= 3` explicit business options awaiting sign-off;
     4) **Loop Position**: `Step 0A (L1 PRD) ──▶ Confirm to proceed to Step 0B (L2 Architecture & Prototype)`.
   - **HARD STOP** until explicit user approval.

## Step 0B: L2 System Architecture & Storyboard Prototype + Isolated `architect` (Mode A) Review

1. **Draft L2 System Architecture**:
   - **Per-File Local-First Template**: Check project `<templates_dir>` (default `docs/templates/`) first for `arch-design.md` (or `轻量系统架构设计模板.md`); if absent, load `../../templates/arch-design.md`.
   - Save to `docs/design/architecture/YYYY-MM-DD-系统技术架构与选型方案.md`.
   - Enforce: ADR tradeoff matrix, 6-layer logical diagram (stateless capability plane vs stateful biz plane), Day-1 `tenant_id` & SSOT dictionary baseline, dual-layer RBAC, ACL isolation, and `feedback_record` closed-loop table.
2. **Full-Flow Storyboard HTML Prototype (When UI Applies)**:
   - Read existing master CSS/design tokens first (**Tokens First**); never invent clashing colors or thick toy borders.
   - Render a **flat full-flow storyboard** showing ALL main screens + error/empty branches side-by-side (never hide downstream screens behind click-only modals).
3. **Markdown Self-Audit**, then spawn a **zero-history read-only architect subagent** (inline `../../reviewers/architect.md` Mode A when sandbox-restricted), fed with: `.sop-profile.yaml` + optional project `AGENTS.md`/`CLAUDE.md` + approved L1 PRD + drafted L2 Arch (+ prototype).
4. **Fix & Stage Handover Report**:
   - Fix objective P0/P1 gaps (1 round max), then output a compact **Stage Handover Card** (do not re-paste full docs):
     1) **Deliverables Manifest Table**: ALL produced/updated files this step (`L2 系统技术架构与选型方案`, `HTML 全流程故事板原型`, updated `docs/README.md` / `.sop-profile.yaml` if touched) with clickable links, 1-line summary, and status (`🟡 待拍板`);
     2) **Review & Gate Conclusion**: `architect (Mode A)` verdict, fixed P0/P1 gaps & visual/token audit check;
     3) **Key Tradeoffs**: `<= 3` ADR/architecture decisions with recommendation;
     4) **Loop Position**: `Step 0B (L2 Arch + Prototype) ──▶ Confirm to proceed to Step 1 (Phase Spec / Express-Track)`.
   - **HARD STOP** for explicit user approval before `sop-spec-and-review`.
