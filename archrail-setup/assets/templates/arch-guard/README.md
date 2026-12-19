# ArchRail 机械架构守卫落盘指南（`tests/arch`）

机械守卫把“架构规范与活图纸同步”转化为普通自动化测试，纳入本地提交与 CI 门禁。

## 四项核心检查能力
1. **依赖方向守卫**：基于包/模块导入关系阻断逆向依赖与非法直连；
2. **命名与生产卫生守卫**：拦截临时词/阶段编号文件名、禁词原语与生产测试后门；
3. **两级活图纸防漂移守卫**：
   - `ARCHITECTURE_MAP.md` ≤ 320 行、`WIRING_LEDGER.md` ≤ 280 行；
   - 各模块 `INDEX.md` 按目录内非测试生产文件数实行四档行数上限（`1–6` ≤ 160、`7–14` ≤ 240、`15–24` ≤ 320、`≥ 25` ≤ 420）；
   - 非测试生产文件双向对齐（禁漏登、禁已删幽灵文件名）；
   - 导出符号全覆盖 + 反引号显式具体签名的顶层形参数量校验；
4. **守卫自证单测**：为守卫规则自身写负向测试用例，确保故意制造的漂移必定报错。

## 已有项目「存量基线豁免（Baseline Grandfathering）」机制
接入存量项目时，在守卫旁创建只读 JSON 文件 `arch_baseline.json`：
```json
{
  "description": "已有项目接入 ArchRail 时冻结的存量历史豁免清单：只允许缩减，严禁新增。",
  "exemptNamingFiles": [],
  "exemptDepViolations": [],
  "pendingIndexModules": []
}
```
- **运行规则**：
  - 清单内已存在的历史项暂不触发失败（确保接入首日 CI 全绿）；
  - **任何新增文件或清单外的新违规立即报错阻断**；
  - 若某历史违例已被重构修复但仍留在 `arch_baseline.json` 中，提示或报错督促移除（保证基线单调收敛至空）。

## 多语言模板
- **Go 项目**：使用 [go_arch_guard_test.go.tmpl](./go_arch_guard_test.go.tmpl) 落地至 `tests/arch/arch_guard_test.go`，运行 `go test -race -count=1 ./...`。
- **TypeScript / JS 项目**：使用 [ts_arch_guard.mjs.tmpl](./ts_arch_guard.mjs.tmpl) 落地至 `scripts/arch-guard.mjs`，接入 `package.json` 的 `arch:check` 脚本。
- **Python / Rust / Java 项目**：按同等四项规则落地为 `pytest`（用标准库 `ast` 解析导出符号与形参数量）、`cargo test` 或 `ArchUnit` 测试。
