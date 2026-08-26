-- ============================================================
-- 战令(特享豪礼)开通统计 —— 带占比 + 全服合计行
-- 在 02 A 版基础上加 占比列, 并用 GROUPING SETS 追加一行全服合计
-- ============================================================
WITH user_open_cnt AS (
  SELECT
    area_id,
    group_id,
    character_id,
    COUNT(1) AS open_cnt
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
  GROUP BY area_id, group_id, character_id
),
agg AS (
  SELECT
    NVL(CAST(area_id  AS STRING), 'ALL') AS area_id,
    NVL(CAST(group_id AS STRING), 'ALL') AS group_id,
    SUM(IF(open_cnt = 1,  1, 0)) AS open_1_users,
    SUM(IF(open_cnt = 2,  1, 0)) AS open_2_users,
    SUM(IF(open_cnt = 3,  1, 0)) AS open_3_users,
    SUM(IF(open_cnt >= 4, 1, 0)) AS open_4plus_users,
    COUNT(1)                     AS total_users,
    SUM(open_cnt)                AS total_orders
  FROM user_open_cnt
  GROUP BY area_id, group_id
  GROUPING SETS ((area_id, group_id), ())    -- 明细行 + 一行全服合计
)
SELECT
  area_id,
  group_id,
  open_1_users,
  open_2_users,
  open_3_users,
  open_4plus_users,
  total_users,
  total_orders,
  ROUND(open_1_users / total_users, 4) AS open_1_ratio,
  ROUND(open_2_users / total_users, 4) AS open_2_ratio,
  ROUND(open_3_users / total_users, 4) AS open_3_ratio,
  ROUND(total_orders / total_users, 2) AS avg_open_per_user   -- 人均开通次数
FROM agg
WHERE total_users > 0
ORDER BY area_id, group_id;
