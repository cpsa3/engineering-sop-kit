---
name: sop-mr-release-audit
description: Use when auditing a merge request, pull request, or release candidate branch diff against master/main for production go/no-go readiness across dev, architecture, QA, and SRE/ops dimensions, producing a concise Markdown audit report (works standalone even without .sop-profile.yaml).
---

# Pre-Release MR / Branch Diff Audit (Gatekeeper Mode)

## Overview

Zero-bootstrap, read-only **Gatekeeper** audit for reviewing someone else's branch/MR/PR before production release (orthogonal to Maker-side `sop-tdd-and-pulse-review`). Verifies ground truth from Git, cross-checks repo incident/pitfall memory, audits across **Dev × Arch × QA × SRE/Ops**, and writes a concise Pyramid + First-Principles + Occam's-Razor report.

## Step 1: Deterministic Read-Only Preflight (Zero-Trust)

1. Locate this kit root cleanly (even through symlinks) via realpath of this skill directory (`../../scripts/`, `../../reviewers/`, `../../templates/`).
2. Run `../../scripts/mr-audit-preflight.sh --repo <target_repo> [--base <base>] [--head <head>]` to collect:
   - Exact `base` / `head` / `merge-base` SHAs and working tree cleanliness;
   - **Two-dot drift** (`<head>..<base>`): detect unmerged hotfixes on `base` that direct deployment would regress;
   - **Three-dot net diff** (`<base>...<head>`), high-risk radar (SQL/DDL, queries, auth, deps, tests), and recommended audit tier (`Standard` vs `Deep`);
   - Repo memory files (`.sop-profile.yaml`, `AGENTS.md`, `docs/guides/pitfalls-handbook.md`, `llm-wiki/pitfalls/`, existing review dirs).
3. If the user attached a change manifest or PR description, **never trust claims blindly**—verify every claim (commit SHAs, DDL presence, test counts, dependency parity) against actual Git/code facts.

## Step 2: Adaptive Four-Lens Audit & Verification

Read `../../reviewers/mr-release-gatekeeper.md` (inline its checklist into subagents when running in workspace-restricted sandboxes). Never modify business source code during an audit.

1. **Pitfall Cross-Check First**: Inspect discovered `AGENTS.md`, `pitfalls-handbook.md`, `llm-wiki/pitfalls/`, and `sql/` to extract known production indexes, incidents, and framework traps relevant to touched tables/modules.
2. **Adaptive Execution Tier** (user keyword `"深审"` forces `Deep`):
   - **Standard** (`code_files <= 20` and `total_churn <= 1000` and no SQL/DDL/deps changes): Run a single thorough read-only audit covering all 4 lenses (Dev, Arch, QA, SRE/Ops) + read full surrounding context of every changed file/caller/callee.
   - **Deep** (`code_files > 20` OR `total_churn > 1000` OR touches SQL/DDL/deps/core high-risk domains): Pre-collect and inline `git diff` / `git log`, actual unit-test output, and any external manifest/attachment text into the prompt before dispatching, so **2 parallel zero-history read-only subagents** (**Track 1 (Dev + Arch)** || **Track 2 (QA + SRE/Ops)**) operate purely via in-repo `read_file` without hitting sandbox CLI/external-path timeouts; then synthesize and deduplicate as Chief Gatekeeper.
3. **Real Test Verification**: Execute the relevant module unit tests (read-only) and verify actual `Tests run > 0` (watch out for profile/tag filters or `skipTests` causing zero-test false greens) and inspect test code for mock-masked bugs.

## Step 3: Write Concise Report & Brief Handover

1. **Resolve Output Directory (Adaptive Local-First)**:
   - `.sop-profile.yaml` `docs.reviews_dir` / `docs.reports_dir` (if configured) -> else existing `docs/reviews/` in target repo (preserve repo convention) -> else `docs/reports/` (SOP standard).
   - Filename: `YYYY-MM-DD-<branch-or-mr-slug>-review.md`.
2. **Template Local-First Override**: Load `<target_repo>/docs/templates/mr-release-audit-report.md` if present; otherwise load `../../templates/mr-release-audit-report.md`. Enforce strict **Occam's Razor** (target `<= 130` lines, no filler or redundant prose) and peer-friendly typography:
   - Keep Pyramid / First-Principles / Occam's-Razor as **silent writing principles** (never stamp meta jargon like `结论先行` / `MECE` / `第一性原理` / `奥卡姆剃刀` into visible headings);
   - Use objective `P0/P1/P2` counts (never subjective percentage scores like `35/100`), neutral peer-review wording, `ClassName#method:line` anchors, minimal inline backticks (code/paths/SQL only), and role-grouped checklists.
3. **Chat Reply Hygiene**: After writing the report file, reply in **<= 6 lines**: clickable file link, Go/No-Go verdict, P0/P1 counts with 1-line headlines, and zero full-text repetition.
