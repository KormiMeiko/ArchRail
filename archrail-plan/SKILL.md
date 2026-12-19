---
name: archrail-plan
description: Design dependency-ordered, vertically interleaved DAG Wave roadmaps and progress boards for multi-feature sprints, architectural refactors, or batch defect remediation, and enforce the human approval gate before coding begins. Use whenever the user asks to plan a multi-step engineering initiative, prioritize and sequence a list of bugs/defects across backend and frontend, or create a wave/slice roadmap — even if they don't say "DAG" or "Wave".
---

# ArchRail Plan（垂直穿插 DAG 规划与审批闸门）

将复杂需求、架构改造或批量缺陷转化为**自底向上依赖清晰、跨端垂直穿插、验证节奏克制**的 Wave/微切片路线图并落盘进度板，**在获得人类明确批准前严禁动工写代码**。

---

## 核心编排铁律

1. **规划先落盘、先审批，绝不抢跑**：
   - 必须把精确的波次拓扑、依赖关系、初步白名单范围与验收门禁写入进度板文档，交由用户审阅并获得明确同意后，才准进入首片 `archrail-precheck`；
   - 即使人类口头说“顺序你来定”，也要先把排期表落盘请人类过目，绝不跳过审批直接写码。
2. **严格自底向上（Bottom-Up）按依赖排波次**：
   - 绝不“挑最容易改的先改”；
   - 排期遵循真实依赖拓扑：`共享契约 / Schema / 迁移` → `底层核心 / 执行器` → `服务端业务域` → `对应前端页面` → `跨模块收敛与封板`。
3. **跨前后端「垂直穿插」而非割裂排期**：
   - 禁止把前端与后端同时并行开跑（后端改动会让前端假设立刻漂移）；
   - 禁止把所有前端全攒到所有后端波次之后（积压大量契约债、反馈极慢）；
   - **正确做法**：前端服务于对应后端，按业务域穿插进同一 Wave，紧随所依赖的后端切片落地；且在规划中明确标出**每个前端切片开工前须基于刚冻结的新后端重跑 `archrail-precheck`**。
4. **单切片粒度红线**：
   - 每个执行切片聚焦 **1 个模块、1 件高内聚的事、约 1–3 个核心生产文件**；
   - 跨服务/跨端任务显式拆为 `W1-a1`（端 A）→ `W1-a2`（端 B）→ `W1-c`（前端），且明确每个串行子切片各自独立走完 6 步闭环（含独立 Pre-Check 与独立红队 `PASS`）。
5. **三层非极端验证节奏**：
   - **切片层（每片全自动）**：单测 + 竞态检测 + 隔离依赖集成测试 + `tests/arch` + 前端 typecheck/build；
   - **中段层（关键底座波次后 1 次）**：聚焦核心链路的实测冒烟；
   - **终验层（全部波次后 1 次）**：真环境/真浏览器 GUI 全链路 E2E 回归 + 现场清理。

---

## 执行步骤

1. **三查定基线**：读取 `AGENTS.md`、`PROGRESS.md`、`ARCHITECTURE_MAP.md` 与当前 Git `HEAD`；若宿主有代码图谱，先确认图谱已与最新 `HEAD` 同步。
2. **只读摸底与依赖建图**：将全部需求或缺陷按“谁依赖谁”归类，识别共享契约变更、跨端影响面与前后端衔接点。
3. **落盘规划进度板**：参考 [assets/WAVE_PLAN.md.tmpl](./assets/WAVE_PLAN.md.tmpl) 生成专项规划进度板（明确注明：**文档中的摸底假设仅作 DAG 路线与参考底稿，实际施工一律以片前最新 `archrail-precheck` 为唯一准绳**）。
4. **停驻汇报并等待批准**：
   - 简洁汇报：共分几个 Wave、几个微切片、关键依赖顺序、三层验证节点、以及需要人类提前拍板的开放架构决策；
   - **明确停驻等待用户批准**，切勿擅自启动 Wave 1 施工。
