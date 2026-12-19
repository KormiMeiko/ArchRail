---
name: archrail-slice
description: Execute a single cohesive micro-slice from a GO Pre-Check blueprint using strict single-channel serial delegation (orchestrator never edits production source directly when subagents are supported), upfront file-layout planning, anti-rework tool guardrails, independent 5-step orchestrator verification, local Conventional Commit, and immediate full code-graph refresh. Use whenever implementing an approved code slice or targeted red-team fix.
---

# ArchRail Slice（单通道微切片施工与五步独立验审）

把一份 `PRE-CHECK: GO` 蓝图（或定向红队修复清单）稳定、零越界、一次全绿地落盘为本地提交，并立即同步代码知识图谱与活图纸。

---

## 一、编排与执行分离铁律

- **支持子智能体的宿主**：**主控严禁亲自修改生产源码**；主控负责写死硬施工单、严格单通道串行派发施工子智能体（同一时刻最多 1 个写通道）、独立执行五步验审、更新总蓝图/进度板、本地提交与刷新代码图谱。
- **单智能体降级宿主**：显式声明进入 `[IMPLEMENT MODE]`，严格遵守下方微切片边界、禁止工具清单与交卷前五步独立自检。
- **严禁编辑失败遗漏**：前置文档（如进度板/总蓝图）更新若发生编辑失败，必须在紧接下一步立刻重读核实并补改成功，严禁与派发施工同批并行。

---

## 二、微切片防返工五铁律（写进每份施工单）

派发施工前，主控必须先完整读取目标核心函数并按 [references/work-order-standard.md](./references/work-order-standard.md) 写死施工单：

1. **单模块、单内聚问题**：绝不把跨独立服务或前后端混派给同一子智能体；聚焦 **1 个模块、1 件高内聚的事、约 1–3 个核心生产文件**；废除僵硬文件数上限，要求动笔前定好文件蓝图一次分文件落盘（禁止先写巨型大文件再拆）。
2. **Step 0 强制终端破冰**：施工子智能体首步直接调用终端执行 `git status --short && git rev-parse --short HEAD`，验证环境与基线洁净，彻底杜绝“无终端幻觉”空转人肉编译。
3. **写死并发、锁序与事务边界**：凡涉及并发、锁、事务、状态机或取消补偿，在施工单里写死辅助函数拆分（严禁循环内 `defer`）、锁序、短事务范围与脱离取消的独立有界收尾上下文。
4. **工具防损坏禁令**：
   - 严禁使用 `replace_all` 批量替换；
   - 严禁用 `sed` / `python` / `cat <<EOF` 等 Shell 命令修改源码；
   - 严禁目录级全仓格式化（如 `gofmt -w .`），只允许对白名单内实际修改的精确文件执行格式化；
   - 严禁使用 `t.Skip` / `skip` 跳过真实依赖测试；
   - 严禁施工子智能体执行 `git commit` 或 `git push`。
5. **真跑自检、禁交假卷**：任何编译、静态检查、单测、竞态或架构守卫非 0 退出码严禁交卷；交卷必须原样粘贴真实测试 `stdout` 摘要、`git status --short` 与活图纸行数。

---

## 三、主控五步独立验审与入库闭环

施工交卷后，主控绝不轻信口头汇报，必须独立执行全部 5 步：

1. **Step 1 · 越界闸门**：执行 `git status --short`、`git diff --stat`、`git diff --check` 与精确文件格式化检查；任何白名单外修改立即拦截回退。
2. **Step 2 · 双面 Diff 审阅**：
   - 审生产代码：检查是否私拉新管、是否存在锁序/事务内等网络/吞错/契约偏移；
   - 审测试代码：检查是否真触发目标分支与故障注入、断言是否绑定本次资源 ID 与错误码、是否存在假绿风险。
3. **Step 3 · 独立实跑黄金验证链**：
   - 亲自运行静态分析、竞态/单元测试（共享数据库集成测试加串行参数如 `-p 1`）、前端 `typecheck`/`test`/`build` 与全仓机械守卫（`tests/arch`）。
4. **Step 4 · 活图纸核对与本地提交**：
   - 核实变更模块 `INDEX.md`（行数未超四档上限、签名与语义 100% 同步）；如新增/删除生产文件导致总蓝图文件数变化，由主控同步更新 `ARCHITECTURE_MAP.md` 并复跑 `tests/arch`；
   - 执行本地 Conventional Commit（如 `feat(<scope>): ...` / `fix(<scope>): ...`），**未经人类明确指令严禁 `git push`**。
5. **Step 5 · 立即刷新代码知识图谱**：
   - 若宿主已配置代码知识图谱（如 CBM），立即执行全量刷新并核实零跳过、零解析失败；
   - 紧接进入 `archrail-redteam` 独立只读红队审查。
