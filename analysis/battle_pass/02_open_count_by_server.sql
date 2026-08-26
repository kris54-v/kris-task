-- ============================================================
-- 战令(特享豪礼)开通统计 —— 正式口径
-- 各区服 开通1次 / 2次 / 3次 的人数
-- 表: dw.cqsjws_money_glog   区服: area_id + group_id
-- 时间: part_date >= '2026-06-26'   (截图里是 07-26, 跑之前确认)
-- ============================================================

-- ---------- A 版: 按"开通行数"计次(每买一次写一行日志) ----------
WITH user_open_cnt AS (
  SELECT
    area_id,
    group_id,
    character_id,
    COUNT(1) AS open_cnt
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
    -- AND change_type = 2          -- 按 01[3] 结果补: 只留"扣钱=购买"的方向
    -- AND sub_reason = 'xxx'       -- 按 01[3] 结果补: 只留购买那一类, 排除领奖/补发
  GROUP BY area_id, group_id, character_id
)
SELECT
  area_id,
  group_id,
  SUM(IF(open_cnt = 1,  1, 0)) AS open_1_users,
  SUM(IF(open_cnt = 2,  1, 0)) AS open_2_users,
  SUM(IF(open_cnt = 3,  1, 0)) AS open_3_users,
  SUM(IF(open_cnt >= 4, 1, 0)) AS open_4plus_users,   -- 正常应为 0, 不为 0 说明口径脏
  COUNT(1)                     AS total_users,        -- 该区服开通过的总人数
  SUM(open_cnt)                AS total_orders        -- 该区服开通总次数
FROM user_open_cnt
GROUP BY area_id, group_id
ORDER BY area_id, group_id;


-- ---------- B 版: 按"档位去重"计次(战令分三档, 同档重复买只算一次) ----------
-- 若 01[2] 显示 detail 里带 texianghaoli1 / 2 / 3 之类档位后缀, 用这版
WITH user_open_cnt AS (
  SELECT
    area_id,
    group_id,
    character_id,
    COUNT(DISTINCT detail) AS open_cnt   -- detail 即档位标识; 若档位在 item_name_list 则换成它
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
  GROUP BY area_id, group_id, character_id
)
SELECT
  area_id,
  group_id,
  SUM(IF(open_cnt = 1,  1, 0)) AS open_1_users,
  SUM(IF(open_cnt = 2,  1, 0)) AS open_2_users,
  SUM(IF(open_cnt = 3,  1, 0)) AS open_3_users,
  SUM(IF(open_cnt >= 4, 1, 0)) AS open_4plus_users,
  COUNT(1)                     AS total_users,
  SUM(open_cnt)                AS total_orders
FROM user_open_cnt
GROUP BY area_id, group_id
ORDER BY area_id, group_id;


-- ---------- C 版: 账号维度(mid 去重, 一个账号多角色只算一人) ----------
-- 对外汇报"人数"时通常要这版; 和 A 版差多少能看出多角色重复开的量
WITH user_open_cnt AS (
  SELECT
    area_id,
    group_id,
    mid,
    COUNT(1) AS open_cnt
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
  GROUP BY area_id, group_id, mid
)
SELECT
  area_id,
  group_id,
  SUM(IF(open_cnt = 1,  1, 0)) AS open_1_users,
  SUM(IF(open_cnt = 2,  1, 0)) AS open_2_users,
  SUM(IF(open_cnt = 3,  1, 0)) AS open_3_users,
  SUM(IF(open_cnt >= 4, 1, 0)) AS open_4plus_users,
  COUNT(1)                     AS total_users,
  SUM(open_cnt)                AS total_orders
FROM user_open_cnt
GROUP BY area_id, group_id
ORDER BY area_id, group_id;
