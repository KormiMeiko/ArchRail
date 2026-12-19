---
name: archrail-precheck
description: Perform a strict read-only Pre-Check impact and contract audit immediately before implementing any code slice (including split sub-slices and frontend slices following newly frozen backend changes). Produces a definitive GO/NO-GO verdict, corrects stale planning assumptions against real HEAD code, and locks the exact file whitelist, concurrency/transaction boundaries, and test matrix. Use before starting any non-trivial code edit or micro-slice.
---

# ArchRail Pre-Check（片前只读影响面审计与契约动态绑定）

在动手写任何一行生产代码之前，基于**最新 `HEAD` 与刚刷新的代码知识图谱**做一次 100% 只读架构审计，提前暴露“规划文档假设与真实代码的偏差”，消灭返工根源。

---

## 强制触发规则
以下三种场景**必须**各自独立运行一次 `archrail-precheck`，绝不复用旧结论：
1. 进入任意一个改代码微切片之前；
2. 大切片拆分为串行子切片（如 `a1` → `a2`）时，前序子切片提交并刷图谱后，后续每个子切片动工前；
3. 前端切片所依赖的后端切片通过红队 `PASS` 并刷图谱后，前端动工前必须现场重跑以绑定冻结后的真实新契约。

## 严格只读禁令
- 严禁修改、新建或删除任何文件；
- 严禁运行会写入构建缓存或修改数据库的命令；
- 严禁执行 `git commit` 或 `git push`；
- 若宿主支持独立子智能体，派发只读子代理执行；若为单智能体宿主，显式声明进入 `[PRE-CHECK READ-ONLY MODE]`。

---

## 六步核查主线（详表见 [references/precheck-checklist.md](./references/precheck-checklist.md)）

1. **基线与图谱核验**：确认工作区洁净、记录当前 `HEAD`，若已配置代码图谱确认图谱已同步至该 `HEAD`。
2. **上游冻结契约核死**：读取最新共享契约、真实数据库 DDL（列名、约束、外键级联、状态枚举）与 REST/RPC 处理器，逐项比对规划假设，**把所有“以为是 X、代码里其实是 Y”的误区全部抓出来**。
3. **全仓调用方与导出边界追踪**：优先通过代码图谱（或 LSP/静态检索）穷举待改符号的全部生产调用方、导出边界与公共工具复用方，避免顺手扩大共享辅助函数行为误伤其他模块。
4. **并发、锁序、事务与取消边界敲定**：明确短事务范围、行锁/分布式锁获取顺序与租期核算、事务外网络调用、脱离调用方取消的有界收尾上下文，杜绝在施工时让写码代理临场猜。
5. **既有测试与迁移约束核查**：检查本次改动是否需要新建 DB 迁移（默认优先 0 新增迁移），检查现有单测/集成测试中按文本/断言锁死的兼容性约束。
6. **冻结施工蓝图**：产出精确物理写入白名单、活图纸容量核实（`INDEX.md` 当前行数 vs 四档上限）与防红队返工的必测正反例矩阵。

---

## 强制输出结构

```markdown
# <切片编号> 片前只读 Pre-Check 结论

## 1. 裁决
**PRE-CHECK: GO**（或 **PRE-CHECK: NO-GO** + 阻断原因）
基线：`HEAD = <hash>`（洁净）｜图谱状态：`<节点/边数 或 静态检索>`

## 2. 规划假设 vs 代码真相（防返工纠偏表）
| 易错假设 | 真实代码事实（含 file:line） | 施工决策 |
|---|---|---|

## 3. 契约、并发、锁序与事务边界不变量
- 线缆/API/DDL 精确契约：...
- 锁序与事务边界：...
- 取消/超时与失败收敛语义：...

## 4. 冻结物理写入白名单与测试矩阵
- 白名单（精确绝对路径，零计划外文件）：...
- 既有测试兼容硬约束：...
- 必测反例矩阵（零 skip，覆盖正常/异常/并发/权限）：...
```
