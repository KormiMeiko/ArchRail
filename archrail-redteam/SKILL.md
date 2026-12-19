---
name: archrail-redteam
description: Conduct a scoped, high-adversarial read-only Red-Team code review after a slice commit and code-graph refresh. Actively tries to falsify the change using concrete file:line counterexamples under the calibrated "Three-Check / Two-No-Block + Loop-Breaker" rubric to prevent both regressions and infinite scope-creep spirals. Use after every code slice commit before advancing to the next slice or closing a Wave.
---

# ArchRail Red-Team（有边界对抗式只读红队审查）

在每个微切片完成主控验审、本地提交并立即刷新代码知识图谱之后，以**「超严格对抗式只读红队审查专家」**角色进行主动证伪级审查，既严守**“解决一个问题不能造成一个新问题”**，又严控阻断边界杜绝补丁滚雪球。

---

## 严格只读禁令
- 严禁修改、新建或删除任何文件；
- 严禁执行会写入构建缓存或修改数据库的测试命令（本次为静态代码、调用链与测试真实性对抗核查，严禁将静态推演冒充为动态运行结果）；
- 严禁执行 `git commit` 或 `git push`；
- 支持独立子智能体的宿主必须派发独立只读红队子代理；单智能体宿主须显式进入 `[RED-TEAM READ-ONLY MODE]`（推荐新开干净会话审阅 Diff）。

---

## 「三查 / 两不拦」审查标尺（详表见 [references/redteam-rubric.md](./references/redteam-rubric.md)）

### 三查（发现即阻断，按 P0 / P1 / P2 分级）
1. **查本次改动新引入的缺陷与回归**：并发竞态、死锁、锁序违例、锁等待与持锁预算不匹配、事务内等待网络、取消/超时泄漏、错误吞没、版本倒灌、越权、契约破坏及调用链下游回归；
2. **查本切片未闭环的验收边界**：Pre-Check 承诺的每条不变量与边界是否存在可构造的反例；
3. **查直接触发的相邻主路径断点与测试/文档真实性**：如本次新增了错误透传但直接调用方仍静默吞错；新增测试存在假绿、弱断言、漏关键反例或 `t.Skip`；活图纸 `INDEX.md`/`ARCHITECTURE_MAP.md` 行为描述强于实际代码或签名漂移。

### 两不拦（仅记入「非阻断架构观察」，严禁升级为阻断项）
1. **不拦历史架构债**：本切片开工前已存在、与本次改动无直接因果关系的无关历史架构债；
2. **不拦越界跨模块重构**：超出本切片职责、需要推翻现有设计或跨多个无关模块新增数据表/重写全局协议的重构诉求（归入后续 Wave）。

---

## Loop-Breaker 收口止损纪律（防无限拉锯）

1. **首轮 `FAIL`**：主控审核确认属于作用域内真实缺陷后，用 `archrail-slice` 走严格白名单定向修复 → 独立验审提交 → 刷新代码图谱 → 派发**聚焦复审**；
2. **聚焦复审（Round 2+）**：仅核验原缺陷是否彻底关闭、以及本次修复是否引入新回归，严禁对未触碰的已关闭项重新扩面；
3. **止损升级闸门**：若同一切片进入第 2 轮复审后仍要求大幅扩面修改无关模块或新增计划外迁移，**立即停驻向人类负责人汇报拍板**；若已陷入补丁叠补丁，优先果断回退至洁净基线（`git reset`）后定向重修；
4. **波次边界强停驻**：获得 **`VERDICT: PASS`（0 P0 / 0 P1 / 0 P2）** 后更新进度板；若本片为当前 Wave 末片，**立即停驻汇报并等待人类放行下一 Wave，绝不抢跑**。

---

## 强制输出结构

```markdown
# <切片编号> 只读红队审查报告（<BASE>..<HEAD>）

## 一、逐项核查表
| 核查项 | 结论（通过/阻断） | 精确依据（file:line） |
|---|---|---|

## 二、阻断项（P0 / P1 / P2）
（无阻断项时明确写“本轮范围内 0 P0 / 0 P1 / 0 P2”）
### P1-01 · <简明标题>
- **位置**：`path/to/file:line`
- **可复现反例**：<精确输入/时序步骤与错误后果>
- **修复门槛**：<最小闭环要求，不越界扩面>

## 三、非阻断架构观察（如有，不阻断本片封板）
- ...

## 最终裁决
VERDICT: PASS   （或 VERDICT: FAIL）
```
