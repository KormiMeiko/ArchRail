---
name: archrail-setup
description: Initialize and bootstrap ArchRail AI-agentic engineering governance for either a brand-new project (Greenfield interactive setup wizard) or an existing codebase (Brownfield read-only codebase reconnaissance first, then findings-driven multi-turn alignment with non-destructive baseline grandfathering). Use whenever the user wants to initialize a new project with AI engineering guardrails, onboard an existing repo onto structured agentic development, set up AGENTS.md, live architecture maps, module INDEX cards, or mechanical arch guardrails — even if they just say "帮我初始化这个项目的 AI 开发规范" or "set up this repo for AI coding".
---

# ArchRail Setup（双轨交互式开箱初始化）

为**新项目**或**已有项目**完成 ArchRail 工程治理底座的交互式初始化：生成贴合项目真实结构的 `AGENTS.md`、`ARCHITECTURE_MAP.md`、模块施工卡 `INDEX.md`、`PROGRESS.md`、ADR 目录与机械化架构守卫（`tests/arch`），并实跑首轮守卫全绿交付。

> **跨宿主原则**：执行前先按 [references/capability-matrix.md](./references/capability-matrix.md) 静默探测当前宿主能力（是否支持独立子智能体、代码知识图谱、原生持久记忆、结构化多选问答、浏览器工具），按降级矩阵优雅适配，绝不因缺少某宿主专有工具而中断。

---

## Step 0：静默工作区探测与模式自动判定（只读）

在向用户提出任何问题之前，先执行一次轻量只读探测（严禁写入或修改任何文件）：

1. 若当前环境可用 Bash/Shell，运行内置只读扫描脚本获取项目快照：
   ```bash
   bash <skill-dir>/scripts/recon_scan.sh "<project-root>"
   ```
   （无 Bash 环境时，用只读文件列举与检索工具完成等效检查：Git 提交数、语言/文件数、顶层目录、包清单与现有 `AGENTS.md`/`README.md`/CI 配置。）
2. 根据探测结果自动判定开箱模式：
   - **模式 A · 新项目（Greenfield）**：目录为空、无业务源码文件，或仅有刚初始化的空骨架/包清单（如 < 5 个非配置文件且无业务模块）。
   - **模式 B · 已有项目（Brownfield）**：已存在业务源码、目录分层或历史 Git 提交。
3. **向用户简短汇报探测结果并确认模式**：
   - 模式 A：说明已确认当前为空白/新项目，准备通过 **4 轮聚焦对话**（类似 `setup` 向导，每轮附推荐默认值）完成初始化；
   - 模式 B：说明已识别到既有项目（报出核心语言、文件规模、主要目录），准备先做 **1 次静默只读代码通读**（零改动）生成《代码库勘测简报》，再基于事实与用户做 **3 轮对齐拍板**完成无损接入。

---

## 模式 A：新项目交互式向导（Greenfield Setup）

按 [references/greenfield-interview.md](./references/greenfield-interview.md) 严格执行 4 轮渐进式对话：

- **原则**：
  - 每次只问 **1 轮（3–4 个聚焦决策）**，每题给清晰推荐选项，允许用户直接回复“全按推荐”或只改例外项；
  - 绝不一次性抛出十几道问题轰炸用户；
  - 绝不在用户确认 Round 4 的《生成蓝图预览》前擅自写文件。
- **4 轮主线**：
  1. **Round 1**：项目形态、技术栈、源码物理作用域（活跃根 vs. 只读冻结/参考目录）、语言注释与 Git 推送红线；
  2. **Round 2**：分层依赖方向、共享契约真源（Contract-as-Code）、全站公共管网 SSOT 与安全/生产卫生红线；
  3. **Round 3**：黄金验证命令链、隔离开发容器约定与协作强度（完整 6 步闭环 vs. 轻量模式）；
  4. **Round 4**：展示《初始化落盘清单与规则摘要》→ 获确认后基于 `assets/templates/` 生成全部文件并实跑首轮机械守卫自检。

---

## 模式 B：已有项目通读与无损接入（Brownfield Setup）

已有项目严禁“盲问”和“一刀切破坏现有 CI”，严格按三阶段推进：

### Phase 1：静默只读代码通读（零改动）
按 [references/brownfield-recon.md](./references/brownfield-recon.md) 执行 5 维只读勘测：
1. 仓库拓扑、语言占比与构建/测试/CI 命令；
2. 模块目录分层与各模块非测试生产文件数（用于判定四档 `INDEX.md` 行数上限）；
3. 公共基础设施管网（DB/缓存/鉴权/日志/协议/配置）与依赖现状；
4. 现有文档（`README`/`AGENTS.md`/ADR/规范）与测试现状；
5. 潜在架构债、逆向依赖与命名/卫生历史违例抽样。

向用户呈现不超过 1 页的**《代码库只读勘测简报》**（带精确目录路径与数字，证明已读懂真实仓库）。

### Phase 2：基于事实的 3 轮精准对齐
按 [references/brownfield-align.md](./references/brownfield-align.md) 围绕勘测简报与用户完成 3 轮决策：
1. **Round 1**：纠偏分层边界，锁定活跃开发目录、只读冻结/历史遗留目录与扫描排除目录；
2. **Round 2**：拍板存量架构债策略——默认推荐**「存量基线豁免（Baseline Grandfathering）+ 增量零容忍」**，确保新代码 100% 受守卫保护且存量 CI 首日全绿；
3. **Round 3**：拍板活图纸覆盖策略（中小仓一次性建卡 / 大型仓先建总蓝图 + 高频核心域 `INDEX.md`，其余“改到哪建到哪”）与验证命令链。

### Phase 3：无损初始化落盘与首跑验证
向用户展示《无损落盘清单》获批准后，基于 `assets/templates/` 生成定制化文件（绝不覆盖或破坏用户既有业务源码与运行配置）：
1. 生成/合并 `AGENTS.md`、`ARCHITECTURE_MAP.md`、首批 `INDEX.md`、`PROGRESS.md`、`docs/adr/`；
2. 生成**基线感知版机械守卫**（参考 `assets/templates/arch-guard/`，将 Round 2 确认的历史违例写入只读豁免基线文件）；
3. 触发首次全量代码图谱索引（若宿主已配置）并初始化记忆约定；
4. **实跑机械守卫与既有构建/测试链**，确认首日全绿并输出《ArchRail 初始化交付报告》。

---

## 交付清单（两种模式通用验收门槛）

完成初始化时，必须逐项核验并向用户汇报：
- [ ] `AGENTS.md` 已落盘且与项目真实目录、命令、依赖方向 100% 匹配（无未替换占位符 `{{...}}`）；
- [ ] `ARCHITECTURE_MAP.md` 已登记真实分层、公共管网 SSOT 与模块指针表（≤ 320 行）；
- [ ] 首批模块 `INDEX.md` 严格符合四段结构与四档行数上限（160 / 240 / 320 / 420 行）；
- [ ] 机械守卫（`tests/arch` 或对应语言守卫脚本）已真实运行通过（贴出真实退出码与 stdout）；
- [ ] 代码知识图谱已执行首次全量索引（若宿主支持），或已记录静态检索替代方案；
- [ ] 未擅自执行 `git push`，未破坏已有项目原有构建与测试；
- [ ] 给出清晰的下一步指引（如用 `archrail-plan` 编排首个波次，或用 `archrail-audit` 做深度体检）。
