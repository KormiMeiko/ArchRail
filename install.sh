#!/usr/bin/env bash
# ArchRail 跨宿主 Skills 套件安装与卸载脚本
# 支持安装至 .agents / zcode / claude / codex / cursor / antigravity / windsurf / 自定义目录

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(cat "${SCRIPT_DIR}/VERSION" 2>/dev/null || echo "1.0.0")"

SKILLS=(
  "archrail-setup"
  "archrail-plan"
  "archrail-precheck"
  "archrail-slice"
  "archrail-redteam"
  "archrail-audit"
)

TARGET="agents"
SCOPE="user"
PROJECT_DIR=""
DEST_DIR=""
MODE="copy"
DRY_RUN=0
UNINSTALL=0

usage() {
  cat <<'EOF'
ArchRail Skills 跨宿主安装脚本

用法:
  ./install.sh [选项]

选项:
  --target <name>     目标宿主（默认: agents）
                      可选: agents | zcode | claude | codex | cursor | antigravity | windsurf
  --scope <scope>     安装范围（默认: user）
                      可选: user | project
  --project <dir>     当 --scope project 时指定项目根目录（默认当前工作目录）
  --dest <dir>        直接指定目标 skills 目录（指定后覆盖 --target 与 --scope）
  --mode <mode>       安装方式（默认: copy）
                      可选: copy（独立拷贝）| symlink（软链接，随套件同步更新）
  --uninstall         从目标目录卸载全部 archrail-* 技能
  --dry-run           仅打印将执行的操作，不实际写入磁盘
  -h, --help          显示帮助信息

示例:
  ./install.sh --target agents --scope user
  ./install.sh --target claude --scope project --project /path/to/repo
  ./install.sh --dest ~/.agents/skills --mode symlink
  ./install.sh --target agents --scope user --uninstall
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET="${2:-}"
      shift 2
      ;;
    --scope)
      SCOPE="${2:-}"
      shift 2
      ;;
    --project)
      PROJECT_DIR="${2:-}"
      shift 2
      ;;
    --dest)
      DEST_DIR="${2:-}"
      shift 2
      ;;
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "错误：未知参数 '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "${MODE}" != "copy" && "${MODE}" != "symlink" ]]; then
  echo "错误：--mode 仅支持 copy 或 symlink，当前为 '${MODE}'" >&2
  exit 1
fi

if [[ "${SCOPE}" != "user" && "${SCOPE}" != "project" ]]; then
  echo "错误：--scope 仅支持 user 或 project，当前为 '${SCOPE}'" >&2
  exit 1
fi

resolve_target_dir() {
  if [[ -n "${DEST_DIR}" ]]; then
    echo "${DEST_DIR}"
    return
  fi

  local base_dir
  if [[ "${SCOPE}" == "user" ]]; then
    base_dir="${HOME}"
  else
    base_dir="${PROJECT_DIR:-$(pwd)}"
  fi

  case "${TARGET}" in
    agents)      echo "${base_dir}/.agents/skills" ;;
    zcode)       echo "${base_dir}/.zcode/skills" ;;
    claude)      echo "${base_dir}/.claude/skills" ;;
    codex)       echo "${base_dir}/.codex/skills" ;;
    cursor)      echo "${base_dir}/.cursor/skills" ;;
    antigravity) echo "${base_dir}/.gemini/antigravity/skills" ;;
    windsurf)    echo "${base_dir}/.windsurf/skills" ;;
    *)
      echo "错误：不支持的 --target '${TARGET}'" >&2
      exit 1
      ;;
  esac
}

TARGET_DIR="$(resolve_target_dir)"

echo "ArchRail v${VERSION}"
echo "目标目录: ${TARGET_DIR}"

if [[ "${UNINSTALL}" -eq 1 ]]; then
  for skill in "${SKILLS[@]}"; do
    dst="${TARGET_DIR}/${skill}"
    if [[ -e "${dst}" || -L "${dst}" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[dry-run] 将移除 ${dst}"
      else
        rm -rf "${dst}"
        echo "已卸载: ${dst}"
      fi
    else
      echo "跳过（不存在）: ${dst}"
    fi
  done
  exit 0
fi

# 校验源技能完整性
for skill in "${SKILLS[@]}"; do
  if [[ ! -f "${SCRIPT_DIR}/${skill}/SKILL.md" ]]; then
    echo "错误：缺少技能入口文件 ${SCRIPT_DIR}/${skill}/SKILL.md" >&2
    exit 1
  fi
done

if [[ "${DRY_RUN}" -eq 0 ]]; then
  mkdir -p "${TARGET_DIR}"
else
  echo "[dry-run] 将创建目录 ${TARGET_DIR}"
fi

for skill in "${SKILLS[@]}"; do
  src="${SCRIPT_DIR}/${skill}"
  dst="${TARGET_DIR}/${skill}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[dry-run] (${MODE}) ${src} -> ${dst}"
    continue
  fi
  rm -rf "${dst}"
  if [[ "${MODE}" == "symlink" ]]; then
    ln -s "${src}" "${dst}"
  else
    cp -R "${src}" "${dst}"
  fi
  echo "已安装 (${MODE}): ${dst}"
done

if [[ "${DRY_RUN}" -eq 0 ]]; then
  echo ""
  echo "ArchRail v${VERSION} 安装完成（共 ${#SKILLS[@]} 项技能）。"
  echo "建议在目标项目中先触发 archrail-setup 完成新项目/已有项目初始化。"
fi
