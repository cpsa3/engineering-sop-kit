#!/usr/bin/env bash
set -euo pipefail

REPO="."
BASE=""
HEAD_REF="HEAD"

usage() {
  cat <<'EOF'
Usage: mr-audit-preflight.sh [--repo <path>] [--base <ref>] [--head <ref>]

Read-only preflight collector for sop-mr-release-audit:
  - Captures exact base/head/merge-base SHAs and working tree status
  - Detects two-dot regression drift (commits in base missing from head)
  - Computes three-dot net diff stats and recommends Standard vs Deep audit tier
  - Flags high-risk signals (SQL/DDL, queries/mappers, auth/controllers, dependencies, tests)
  - Discovers repo memory files (.sop-profile.yaml, AGENTS.md, pitfalls, review dirs/templates)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) REPO="${2:-.}"; shift 2 ;;
    --base) BASE="${2:-}"; shift 2 ;;
    --head) HEAD_REF="${2:-HEAD}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if ! git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: '$REPO' is not a git repository." >&2
  exit 1
fi

if [[ -z "$BASE" ]]; then
  for cand in origin/main main origin/master master; do
    if git -C "$REPO" rev-parse --verify --quiet "$cand" >/dev/null; then
      BASE="$cand"
      break
    fi
  done
fi

if [[ -z "$BASE" ]]; then
  echo "Error: could not auto-detect base branch. Pass --base <ref>." >&2
  exit 1
fi

BASE_SHA="$(git -C "$REPO" rev-parse --short "$BASE")"
HEAD_SHA="$(git -C "$REPO" rev-parse --short "$HEAD_REF")"
MERGE_BASE="$(git -C "$REPO" merge-base "$BASE" "$HEAD_REF")"
MERGE_BASE_SHORT="$(git -C "$REPO" rev-parse --short "$MERGE_BASE")"
CURRENT_BRANCH="$(git -C "$REPO" rev-parse --abbrev-ref "$HEAD_REF" 2>/dev/null || echo "$HEAD_REF")"
DIRTY_COUNT="$(git -C "$REPO" status --porcelain | wc -l | tr -d ' ')"

echo "=== 1. GIT IDENTITY ==="
echo "repo: $(cd "$REPO" && pwd)"
echo "base: $BASE ($BASE_SHA)"
echo "head: $HEAD_REF [$CURRENT_BRANCH] ($HEAD_SHA)"
echo "merge_base: $MERGE_BASE_SHORT"
echo "working_tree_dirty_files: $DIRTY_COUNT"

echo ""
echo "=== 2. BASE DRIFT / TWO-DOT REGRESSION RADAR ($HEAD_REF..$BASE) ==="
BEHIND_COMMITS="$(git -C "$REPO" log --oneline "$HEAD_REF..$BASE")"
if [[ -z "$BEHIND_COMMITS" ]]; then
  echo "behind_base_commits: 0 (head includes all base commits)"
else
  BEHIND_COUNT="$(printf '%s\n' "$BEHIND_COMMITS" | wc -l | tr -d ' ')"
  echo "behind_base_commits: $BEHIND_COUNT  [WARNING: direct deploy from head will regress these commits!]"
  printf '%s\n' "$BEHIND_COMMITS"
  echo "--- Files changed on base since merge-base ---"
  git -C "$REPO" diff --name-status "$MERGE_BASE..$BASE"
fi

echo ""
echo "=== 3. NET BRANCH DIFF ($BASE...$HEAD_REF) ==="
git -C "$REPO" diff --stat "$BASE...$HEAD_REF"
CHANGED_FILES="$(git -C "$REPO" diff --name-only "$BASE...$HEAD_REF")"
TOTAL_FILES=0
CODE_FILES=0
if [[ -n "$CHANGED_FILES" ]]; then
  TOTAL_FILES="$(printf '%s\n' "$CHANGED_FILES" | wc -l | tr -d ' ')"
  CODE_FILES="$(printf '%s\n' "$CHANGED_FILES" | grep -Ev '\.(md|txt|png|jpg|jpeg|svg|gif)$' | wc -l | tr -d ' ' || true)"
fi
NUMSTAT_SUM="$(git -C "$REPO" diff --numstat "$BASE...$HEAD_REF" | awk 'NF>=2 && $1 ~ /^[0-9]+$/ {a+=$1; d+=$2} END {printf "%d %d %d", a+0, d+0, a+d+0}')"
read -r INS DEL CHURN <<< "$NUMSTAT_SUM"
echo "summary: total_files=$TOTAL_FILES code_files=$CODE_FILES insertions=$INS deletions=$DEL total_churn=$CHURN"

echo ""
echo "=== 4. HIGH-RISK SIGNAL RADAR ==="
filter_files() {
  local pattern="$1"
  if [[ -z "$CHANGED_FILES" ]]; then
    return 0
  fi
  printf '%s\n' "$CHANGED_FILES" | grep -Ei "$pattern" || true
}

SQL_DDL="$(filter_files '\.sql$|migration|flyway|liquibase|alembic|prisma/migrations|schema\.')"
QUERY_ORM="$(filter_files 'mapper|repository|dao|\.xml$|query|sql')"
AUTH_ENTRY="$(filter_files 'controller|handler|router|middleware|security|auth|permission|filter|interceptor|guard')"
DEPS_CFG="$(filter_files 'pom\.xml$|package\.json$|package-lock\.json$|pnpm-lock\.yaml$|go\.mod$|requirements\.txt$|pyproject\.toml$|Dockerfile|docker-compose|application.*\.ya?ml$|\.env')"
TESTS_CHG="$(filter_files 'test|spec\.(ts|tsx|js|jsx)$|_test\.go$|Test\.java$')"

print_bucket() {
  local label="$1"
  local items="$2"
  local cnt=0
  if [[ -n "$items" ]]; then
    cnt="$(printf '%s\n' "$items" | wc -l | tr -d ' ')"
  fi
  echo "[$label] ($cnt)"
  if [[ -n "$items" ]]; then
    printf '%s\n' "$items" | sed 's/^/  - /'
  fi
}

print_bucket "SQL/DDL/Migrations" "$SQL_DDL"
print_bucket "Mappers/Queries/ORM" "$QUERY_ORM"
print_bucket "Controllers/Auth/Entry" "$AUTH_ENTRY"
print_bucket "Deps/Build/Config" "$DEPS_CFG"
print_bucket "Test Files" "$TESTS_CHG"

TIER="Standard (single isolated gatekeeper)"
REASONS=()
if [[ "$CODE_FILES" -gt 20 ]]; then REASONS+=("code_files=$CODE_FILES>20"); fi
if [[ "$CHURN" -gt 1000 ]]; then REASONS+=("churn=$CHURN>1000"); fi
if [[ -n "$SQL_DDL" ]]; then REASONS+=("touches SQL/DDL/migrations"); fi
if [[ -n "$DEPS_CFG" ]]; then REASONS+=("touches deps/build/config"); fi
if [[ "${#REASONS[@]}" -gt 0 ]]; then
  TIER="Deep (2-track parallel: Dev+Arch || QA+SRE)"
fi
echo ""
echo "recommended_audit_tier: $TIER"
if [[ "${#REASONS[@]}" -gt 0 ]]; then
  echo "tier_triggers: ${REASONS[*]}"
fi

echo ""
echo "=== 5. REPO MEMORY & OUTPUT DISCOVERY ==="
for rel in \
  ".sop-profile.yaml" \
  "AGENTS.md" \
  "CLAUDE.md" \
  "docs/guides/pitfalls-handbook.md" \
  "llm-wiki/pitfalls" \
  "docs/reviews" \
  "docs/reports" \
  "docs/templates/mr-release-audit-report.md"; do
  if [[ -e "$REPO/$rel" ]]; then
    echo "present: $rel"
  fi
done
