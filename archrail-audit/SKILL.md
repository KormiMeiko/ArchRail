---
name: archrail-audit
description: Run a structured, 100% read-only full-repository health audit after high-density feature sprints or major releases to catch silent semantic drift across live documentation, RBAC/permissions, cross-end contracts, frontend/backend API & event alignment, and cross-module side effects before starting the next milestone. Use when the user asks for a repo-wide health check, doc truthfulness audit, or cross-layer alignment sweep.
---

# ArchRail Audit（周期性全仓只读大体检）

即便每个切片都经过 AST 守卫与红队审查，高密度迭代（20–50 次提交）后，**自然语言语义漂移、跨层未对齐与隐式联动盲区**仍会缓慢累积。本技能在启动下一大阶段前执行**100% 只读、分批串行、带精确证据**的全仓体检，先立账、再经人类评审排波次治理。

---

## 核心纪律
1. **体检阶段绝对只读**：整个审计期间严禁修改任何生产源码、配置文件或迁移脚本（仅更新体检进度账本），**严禁边体检边顺手改代码**破坏稳定基线；
2. **分批控制上下文体积**：按子系统与审计维度切分为可消化的只读批次（如 4–8 批），每批产出一个聚焦子报告，禁止一次性把整仓灌入单次会话；
3. **证据驱动**：每条发现（`AUD-xxx`）必须附精确 `file_path:line_number`、偏差等级（高/中/低）与复现/对比证据；
4. **先评后改**：全部批次体检完结并汇总优先级清单后，停驻交由人类审阅确认，再通过 `archrail-plan` 排入 Wave 分批治理。

---

## 两阶段四维体检框架（详表见 [references/audit-dimensions.md](./references/audit-dimensions.md)）

### 阶段 A：活图纸真伪与机械守卫盲区体检
- **活图纸语义真伪**：逐批对照真实源码核对 `ARCHITECTURE_MAP.md`、`WIRING_LEDGER.md` 与所有模块 `INDEX.md`，抓出“AST 绿灯但表名、事件频道名、枚举值、锁租期或行为描述已过时”的语义漂移，以及是否缺失标准四段结构；
- **覆盖盲区与守卫自身漏洞**：排查尚未被活图纸或 `tests/arch` 覆盖的核心目录（共享包、入口装配、部署脚本、多语言执行器、前端包），并检查机械守卫自身是否存在正则误放行或测试豁免漏洞。

### 阶段 B：跨层系统一致性深度体检
1. **维度 1 · 权限、数据范围与审计全链路**：后端权限点枚举 vs 路由中间件 vs 前端菜单/页签/按钮显隐，检查新接口是否漏挂鉴权；
2. **维度 2 · 跨端/跨服务协议双向对齐**：共享协议中的命令、事件、错误码与结构体字段是否真生产、真消费、无孤儿字段或语义错位；
3. **维度 3 · 前后端 API、实时事件（SSE/WS）与文案一致化**：前端调用的字段与监听的事件频道在后端是否 100% 命中，是否存在残留的开发者术语/黑话或双端体验割裂；
4. **维度 4 · 跨模块隐式联动、数据层与部署配置**：检查模块 A 变更后模块 B（缓存、摘要、审计、回收站、定时任务、健康检查）是否漏联动；核对迁移 SQL、配置键与容器编排环境变量是否一致。

---

## 标准输出：`HEALTH_AUDIT_PROGRESS.md`
在项目根落盘体检进度板，包含：
1. 分批体检进度总表（批次、范围、状态、高/中/低发现数）；
2. 分批次精确发现明细（含 `AUD-xxx` 编号、`file:line`、当前状态 vs 真实代码）；
3. 汇总整改建议（区分「纯活图纸/守卫校准」与「真实业务对齐修复」），停驻等待人类评审后再用 `archrail-plan` 排期。
