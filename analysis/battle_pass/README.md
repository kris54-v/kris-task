# 战令(特享豪礼)开通统计

统计各区服 开通 1 次 / 2 次 / 3 次 的人数。

## 数据源

- 表：`dw.cqsjws_money_glog`（Hive，货币变动流水）
- 圈定战令记录：`detail LIKE '%texianghaoli%'`
- 区服维度：`area_id` + `group_id`
- 玩家维度：`character_id`（角色）/ `mid`（账号）
- 时间：`part_date >= '2026-06-26'`

## 跑的顺序

1. `01_precheck.sql` — 4 个校验，先跑。结果决定第 2 步用哪版。
2. `02_open_count_by_server.sql` — 正式口径，三个版本任选：
   - **A 版**：按开通行数计次（每买一次一行日志）
   - **B 版**：按档位去重计次（战令分三档时用）
   - **C 版**：账号维度（`mid` 去重）
3. `03_with_ratio_and_total.sql` — 在 A 版基础上加占比列和全服合计行。

## 已知待确认

- 时间口径：截图编辑器里是 `2026-07-26`，需求描述里是 `2026-06-26`
- `detail LIKE` 可能把领奖励 / GM 补发 / 退款等行一起捞进来，需要用
  `reason` / `sub_reason` / `change_type` 补过滤（01 的 [3] 会给出取值分布）
- `open_4plus_users` 是体检列：战令若最多开 3 次，这列不为 0 就说明口径有脏数据
