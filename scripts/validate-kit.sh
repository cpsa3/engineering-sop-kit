#!/usr/bin/env bash
set -euo pipefail

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$KIT_ROOT" <<'PY'
import os
import json
import pathlib
import re
import sys

kit_root = pathlib.Path(sys.argv[1])

required_manifests = [
    kit_root / "plugin.json",
    kit_root / ".claude-plugin" / "plugin.json",
    kit_root / ".codex-plugin" / "plugin.json",
    kit_root / ".cursor-plugin" / "plugin.json",
]
versions = set()
for mf in required_manifests:
    if not mf.is_file():
        raise SystemExit(f"Missing manifest: {mf}")
    data = json.loads(mf.read_text(encoding="utf-8"))
    if data.get("name") != "engineering-sop-kit":
        raise SystemExit(f"Invalid manifest name in {mf}: {data.get('name')}")
    if "version" in data:
        versions.add(data["version"])
if len(versions) != 1:
    raise SystemExit(f"Version mismatch across plugin manifests: {sorted(versions)}")
current_version = next(iter(versions))

changelog = kit_root / "CHANGELOG.md"
if not changelog.is_file():
    raise SystemExit(f"Missing CHANGELOG.md: {changelog}")
cl_text = changelog.read_text(encoding="utf-8")
ver_header = re.search(rf"^## \[{re.escape(current_version)}\](?:\s|$)", cl_text, re.MULTILINE)
if not ver_header:
    raise SystemExit(f"CHANGELOG.md missing release note section for manifest version [{current_version}]")
after_header = cl_text[ver_header.end():]
next_header = re.search(r"^## \[", after_header, re.MULTILINE)
section_body = (after_header[:next_header.start()] if next_header else after_header).strip()
if len(section_body) < 40:
    raise SystemExit(f"CHANGELOG.md section [{current_version}] appears empty or too short")

required_reviewers = [
    "prd-challenger.md",
    "architect.md",
    "senior-dev.md",
    "qa-sdet.md",
    "fresh-context-diff.md",
    "mr-release-gatekeeper.md",
]
for rev in required_reviewers:
    p = kit_root / "reviewers" / rev
    if not p.is_file() or not p.read_text(encoding="utf-8").strip():
        raise SystemExit(f"Missing or empty reviewer checklist: {p}")

diff_rev = (kit_root / "reviewers" / "fresh-context-diff.md").read_text(encoding="utf-8")
for kw in ("内嵌核心测试核销简表", "参数化折叠"):
    if kw not in diff_rev:
        raise SystemExit(f"Reviewer fresh-context-diff.md missing required Express/folding keyword: {kw}")

gatekeeper_rev = (kit_root / "reviewers" / "mr-release-gatekeeper.md").read_text(encoding="utf-8")
for kw in ("零信任铁律", "Pitfall Cross-Check", "Two-Dot"):
    if kw not in gatekeeper_rev:
        raise SystemExit(f"Reviewer mr-release-gatekeeper.md missing required keyword: {kw}")

required_templates = {
    "project-sop.template.yaml": ["ui_guardrails", "e2e_track_a", "e2e_track_b"],
    "prd-mvp.md": ["验证假设", "全屏状态与出口矩阵", "自我质量稽核"],
    "arch-design.md": ["架构选型决策矩阵", "六层逻辑架构", "SSOT"],
    "spec-express.md": ["30秒人类拍板摘要卡", "增量契约", "核心测试核销简表", "阶段完成标准"],
    "spec-full.md": ["30秒人类拍板摘要卡", "策略装饰器", "物理 Test Vector", "影子模式"],
    "spec-lite.md": ["30秒人类拍板摘要卡", "动态降级开关清单", "Test Vector", "待拍板事项与回滚策略", "自我质量稽核"],
    "plan-ledger.md": ["30秒人类拍板摘要卡", "阶段目标与价值背景", "Test Cases", "编译与分阶段验证节点", "阶段完成标准"],
    "testing-matrix.md": ["参数化折叠", "Given-When-Then", "双向核销记录"],
    "e2e-report.md": ["390×844", "零横向溢出", "1280×800"],
    "pitfalls-handbook.md": ["落地日期", "深层根因", "终极防范与进化方案"],
    "mr-release-audit-report.md": ["准入裁决", "共性根因", "问题清单与修改建议", "上线前核对清单"],
}
legacy_leak_terms = ["FIRE_REGULATION", "t_plan_peril", "患处照片", "红包/重复提交"]
for tpl, keywords in required_templates.items():
    p = kit_root / "templates" / tpl
    if not p.is_file():
        raise SystemExit(f"Missing template: {p}")
    content = p.read_text(encoding="utf-8")
    if not content.strip():
        raise SystemExit(f"Empty template: {p}")
    for kw in keywords:
        if kw not in content:
            raise SystemExit(f"Template {tpl} missing required section/keyword: {kw}")
    for leak in legacy_leak_terms:
        if leak in content:
            raise SystemExit(f"Domain legacy leakage '{leak}' found in generic template {tpl}")

spec_banned_phrases = ["新增与改动文件清单", "物理变更清单", "目标文件路径"]
for spec_tpl in ("spec-lite.md", "spec-full.md"):
    spec_text = (kit_root / "templates" / spec_tpl).read_text(encoding="utf-8")
    for phrase in spec_banned_phrases:
        if phrase in spec_text:
            raise SystemExit(f"L3/L4 boundary violation: '{phrase}' must live in Plan, not {spec_tpl}")

skills_dir = kit_root / "skills"
skill_dirs = sorted(p for p in skills_dir.iterdir() if p.is_dir())
if len(skill_dirs) != 7:
    raise SystemExit(f"Expected 7 modular SOP skills, found {len(skill_dirs)}")

preflight_script = kit_root / "scripts" / "mr-audit-preflight.sh"
if not preflight_script.is_file() or not os.access(preflight_script, os.X_OK):
    raise SystemExit(f"Missing or non-executable script: {preflight_script}")

name_pattern = re.compile(r"^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$")

for skill_dir in skill_dirs:
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        raise SystemExit(f"Missing SKILL.md: {skill_dir}")
    text = skill_md.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        raise SystemExit(f"Missing YAML frontmatter: {skill_md}")
    _, fm, body = text.split("---", 2)
    fields = {}
    for line in fm.strip().splitlines():
        if ":" not in line:
            raise SystemExit(f"Invalid frontmatter line in {skill_md}: {line}")
        k, v = line.split(":", 1)
        fields[k.strip()] = v.strip().strip("\"'")

    if set(fields) != {"name", "description"}:
        raise SystemExit(f"Frontmatter keys must be strictly name+description in {skill_md}: {sorted(fields)}")
    if fields["name"] != skill_dir.name or not name_pattern.match(fields["name"]):
        raise SystemExit(f"Invalid skill name in {skill_md}: {fields['name']}")
    if not fields["description"].startswith("Use when "):
        raise SystemExit(f"Description must start with 'Use when ': {skill_md}")
    if len(fields["description"]) < 40 or len(fields["description"]) > 500:
        raise SystemExit(f"Description length out of bounds (40..500): {skill_md}")
    if not body.strip():
        raise SystemExit(f"Empty body in {skill_md}")

    for rel in re.findall(r"`(\.\./\.\./(?:reviewers|templates)/[^`]+)`", body):
        resolved = (skill_dir / rel).resolve()
        if not resolved.exists():
            raise SystemExit(f"Broken relative reference {rel} in {skill_md} -> {resolved}")

    openai_yaml = skill_dir / "agents" / "openai.yaml"
    if not openai_yaml.is_file():
        raise SystemExit(f"Missing agents/openai.yaml: {skill_dir}")

# Self-audit: verify no markdown file outside code spans/fences has >= 2 half-width '~' on same line
for md in sorted(kit_root.rglob("*.md")):
    in_fence = False
    for lineno, line in enumerate(md.read_text(encoding="utf-8").splitlines(), 1):
        stripped = line.lstrip()
        if stripped.startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        cleaned = re.sub(r"`[^`]*`", "", line)
        if cleaned.count("~") >= 2:
            raise SystemExit(f"GFM double-tilde collision hazard in {md}:{lineno}: {line}")

print(
    f"Validated engineering-sop-kit: {len(required_manifests)} manifests, "
    f"{len(skill_dirs)} skills, {len(required_reviewers)} reviewers, "
    f"{len(required_templates)} templates (legacy-clean, links & Markdown tilde hygiene passed)."
)
PY
