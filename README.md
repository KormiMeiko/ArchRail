# ArchRail（架构铁轨）

> **大型工程 AI 智能体协同开发标准 Skills 套件（Host-Agnostic Agent Skills Suite）**  
> 适用宿主：ZCode · Claude Code · Codex CLI · Cursor · Antigravity · Gemini CLI · OpenCode · Windsurf 及任意支持开放 `SKILL.md` 规范的编程智能体。

ArchRail 将经过数十万行多语言工程实战验证的 AI 研发纪律封装为一套**开箱即用、渐进披露、宿主无关**的技能包，核心解决大型项目在 AI 长期迭代中的五大失控问题：**架构腐化、文档漂移、上下文失忆、跨端契约断裂、返工滚雪球**。

---

## 一、核心理念

> **不要靠提示词祈祷 AI 不失控，而要用物理隔离、机械守卫、分级活图纸、单通道微切片与有边界的对抗审查，把工程质量焊死在流程里。**

1. **双轨交互式开箱（`archrail-setup`）**：
   - **新项目（Greenfield）**：像专业安装包/脚手架一样，通过 4 轮聚焦对话确认技术栈、物理边界、架构红线与验证链，一键生成全套治理底座并首跑自检。
   - **已有项目（Brownfield）**：先**静默只读通读代码库**（零文件改动），向你呈现《代码库勘测简报》，再基于事实做 3 轮对齐拍板，通过**「存量基线豁免 + 增量零容忍」**实现无损接入，首日不破坏现有 CI。
2. **跨宿主优雅降级**：绝不绑定单一工具链。有子智能体则严格三角隔离，无则自动降级为阶段检查点；有代码知识图谱（如 MCP Code Graph）则零滞后刷新，无则退回 LSP/静态检索 + 强活图纸；有浏览器工具则直操真实 UI，无则走无头浏览器 E2E。
3. **单通道 6 步刚性闭环**：规划审批 → 片前只读 Pre-Check（动态绑定最新契约）→ 单模块微切片串行施工 → 主控五步独立验审与本地提交 → 立即刷新代码图谱 → 有边界对抗式红队审查（`VERDICT: PASS`）→ 波次边界停驻汇报。

---

## 二、套件技能一览

| 技能目录 | 定位 | 典型触发时机 |
|---|---|---|
| [`archrail-setup`](./archrail-setup/SKILL.md) | **双轨开箱初始化** | 新建项目搭底座，或将已有代码库接入 ArchRail 治理体系 |
| [`archrail-plan`](./archrail-plan/SKILL.md) | **垂直穿插 DAG 规划** | 大需求拆解、多缺陷治理、跨前后端分波次排期与审批落盘 |
| [`archrail-precheck`](./archrail-precheck/SKILL.md) | **片前只读预检** | 任何改代码切片（含拆分子切片与前端适配片）动工前的动态契约绑定 |
| [`archrail-slice`](./archrail-slice/SKILL.md) | **单通道微切片施工** | 编写硬施工单、派发单模块串行施工、主控五步独立验审与本地提交 |
| [`archrail-redteam`](./archrail-redteam/SKILL.md) | **有边界对抗红队** | 切片提交后的主动证伪级只读审查（「三查 / 两不拦」+ Loop-Breaker） |
| [`archrail-audit`](./archrail-audit/SKILL.md) | **全仓只读大体检** | 高密度迭代或大版本封板后的四维语义与一致性体检 |

完整方法论与反模式手册见 [`docs/METHODOLOGY.md`](./docs/METHODOLOGY.md) 与 [`docs/ANTI_PATTERNS.md`](./docs/ANTI_PATTERNS.md)。

---

## 三、跨宿主一键安装

套件内置零依赖安装脚本 [`install.sh`](./install.sh)，支持复制到任意目标宿主目录或创建软链接（`--mode symlink`，便于随仓库同步更新）。

### 3.1 常用安装命令

```bash
# 1. 推荐：安装到通用跨工具用户目录 ~/.agents/skills/（ZCode / Codex / 多宿主共享）
./install.sh --target agents --scope user

# 2. 安装到指定项目的跨工具目录 <project>/.agents/skills/
./install.sh --target agents --scope project --project /path/to/your-repo

# 3. 安装到 Claude Code 用户目录 ~/.claude/skills/
./install.sh --target claude --scope user

# 4. 安装到 ZCode 用户目录 ~/.zcode/skills/
./install.sh --target zcode --scope user

# 5. 安装到 Cursor 项目目录 <project>/.cursor/skills/
./install.sh --target cursor --scope project --project /path/to/your-repo

# 6. 以软链接方式安装到任意自定义目录（预演可加 --dry-run）
./install.sh --dest /custom/path/skills --mode symlink

# 7. 卸载已安装的 ArchRail 技能
./install.sh --target agents --scope user --uninstall
```

### 3.2 手动安装（无 Bash 环境 / Windows）
直接将 `archrail-setup`、`archrail-plan`、`archrail-precheck`、`archrail-slice`、`archrail-redteam`、`archrail-audit` 这 6 个目录复制到目标智能体的 `skills/` 目录即可（例如 `.agents/skills/`、`.claude/skills/`、`.zcode/skills/`、`.cursor/skills/`）。

---

## 四、快速开始

安装完成后，在任意目标项目中直接对你的 AI 编程智能体说：

- **新项目初始化**：`用 archrail-setup 初始化这个新项目`
- **已有项目接入**：`用 archrail-setup 先通读这个已有项目，再帮我完成工程规范初始化`
- **规划大任务/多缺陷**：`用 archrail-plan 为这些需求/缺陷排出垂直穿插的 DAG 波次计划`
- **切片动工前预检**：`对 W1-a 执行 archrail-precheck`
- **执行微切片施工**：`按最新 Pre-Check 结果执行 archrail-slice`
- **提交后红队审查**：`对最新提交执行 archrail-redteam`
- **大版本后全仓体检**：`对当前代码库执行一次 archrail-audit 只读体检`

---

## 五、目录结构

```text
.
├── README.md
├── VERSION
├── install.sh                    # 跨宿主安装/卸载脚本
├── docs/
│   ├── METHODOLOGY.md            # 完整正式通用工程方法论
│   └── ANTI_PATTERNS.md          # 8 类高频 AI 失控模式与洁净回退手册
├── archrail-setup/               # 双轨开箱（含多轮剧本、只读勘测脚本、多语言守卫模板）
├── archrail-plan/                # DAG 规划与 Wave 模板
├── archrail-precheck/            # 片前只读预检与核查清单
├── archrail-slice/               # 微切片施工单规范与五步闭环
├── archrail-redteam/             # 「三查/两不拦」红队标尺与 Loop-Breaker
└── archrail-audit/               # 全仓只读四维体检维度手册
```
