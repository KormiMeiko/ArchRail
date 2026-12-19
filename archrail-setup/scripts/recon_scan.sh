#!/usr/bin/env bash
# ArchRail 只读代码库快速勘测脚本（100% 只读，零磁盘写入）
# 用法: bash recon_scan.sh [project_root]

set -euo pipefail

ROOT="${1:-$(pwd)}"
if [[ ! -d "${ROOT}" ]]; then
  echo "错误：目标目录不存在: ${ROOT}" >&2
  exit 1
fi

cd "${ROOT}"

echo "=== ARCHRAIL READ-ONLY RECONNAISSANCE ==="
echo "Target: $(pwd)"
echo ""

echo "--- 1. Git Status ---"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "GitRepo: yes"
  echo "Branch: $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
  echo "Commits: $(git rev-list --count HEAD 2>/dev/null || echo 0)"
  first_commit="$(git log --format='%ad' --date=short --reverse 2>/dev/null | sed -n '1p' || true)"
  latest_commit="$(git log --format='%h %ad %s' --date=short -n 1 2>/dev/null || true)"
  echo "FirstCommit: ${first_commit:-none}"
  echo "LatestCommit: ${latest_commit:-none}"
  dirty_cnt="$(git status --short 2>/dev/null | wc -l | tr -d ' ')"
  echo "DirtyEntries: ${dirty_cnt}"
else
  echo "GitRepo: no"
fi
echo ""

echo "--- 2. Top-Level Entries ---"
ls -la | head -n 40
echo ""

echo "--- 3. Build / Manifest / CI / Agent Config Detection ---"
for f in \
  Makefile Justfile Taskfile.yml \
  go.work go.mod \
  package.json pnpm-workspace.yaml turbo.json lerna.json tsconfig.json \
  Cargo.toml pyproject.toml requirements.txt setup.py \
  pom.xml build.gradle build.gradle.kts CMakeLists.txt \
  docker-compose.yml docker-compose.yaml compose.yml \
  AGENTS.md CLAUDE.md .cursorrules PROGRESS.md ARCHITECTURE_MAP.md \
  .gitlab-ci.yml .github/workflows; do
  if [[ -e "${f}" ]]; then
    echo "FOUND: ${f}"
  fi
done
# 也检查常见子目录（如 src/）下的清单文件
for sub in src backend frontend server client packages apps; do
  if [[ -d "${sub}" ]]; then
    for mf in go.work go.mod package.json pnpm-workspace.yaml Cargo.toml pyproject.toml Makefile AGENTS.md ARCHITECTURE_MAP.md; do
      if [[ -e "${sub}/${mf}" ]]; then
        echo "FOUND: ${sub}/${mf}"
      fi
    done
  fi
done
echo ""

echo "--- 4. Source File Extension Distribution (excluding .git/node_modules/vendor/dist/target/build) ---"
find . \
  \( -name '.git' -o -name 'node_modules' -o -name 'vendor' -o -name 'dist' -o -name 'build' -o -name 'target' -o -name '__pycache__' -o -name '.venv' -o -name '.next' \) -prune \
  -o -type f -print \
  | awk -F/ '{f=$NF; if (index(f, ".") > 1) { n=split(f, a, "."); print a[n] } else { print "(no-ext)" }}' \
  | sort | uniq -c | sort -rn | head -n 20
echo ""

echo "--- 5. Directory Depth <= 2 Overview (file counts per directory) ---"
find . \
  \( -name '.git' -o -name 'node_modules' -o -name 'vendor' -o -name 'dist' -o -name 'build' -o -name 'target' -o -name '__pycache__' -o -name '.venv' -o -name '.next' \) -prune \
  -o -type d -maxdepth 2 -print \
  | sort | head -n 50 | while read -r d; do
    cnt="$(find "${d}" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')"
    echo "  ${d} (direct files: ${cnt})"
  done
echo ""

echo "--- 6. Existing Architecture / Live Docs / ADR / Test Directories ---"
find . \
  \( -name '.git' -o -name 'node_modules' -o -name 'vendor' -o -name 'dist' -o -name 'build' -o -name 'target' \) -prune \
  -o \( -name 'AGENTS.md' -o -name 'ARCHITECTURE_MAP.md' -o -name 'WIRING_LEDGER.md' -o -name 'INDEX.md' -o -name 'ADR-*.md' \) -print \
  | sort | head -n 40
echo "=== END RECONNAISSANCE ==="
