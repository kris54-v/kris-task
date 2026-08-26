-- ============================================================
-- 定位 open_4plus_users 异常 (实测 56,611 人 / 11.4%, 预期应为 0)
-- 战令若最多开 3 次, 这列不为 0 就说明 detail LIKE 捞到了非"开通"行
-- ============================================================

-- [1] 决定性的一条: detail 到底有哪些取值
--     看是"分档"(texianghaoli1/2/3) 还是"分期/分事件"(带日期、带 buy/award 字样)
SELECT detail,
       COUNT(1)                    AS rows_cnt,
       COUNT(DISTINCT character_id) AS uv
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
GROUP BY detail
ORDER BY rows_cnt DESC
LIMIT 100;

-- [2] 验证"次数随时间累积"的猜想
--     把窗口切两半分别统计。若每半段的 open_cnt 上限都 <= 3、
--     只有全窗口才冒出 4+, 说明 texianghaoli 是周期性可重复购买/领取的,
--     "开通3次"必须限定在单个周期内算, 不能跨 2 个月累加
SELECT half, open_cnt, COUNT(1) AS user_cnt
FROM (
  SELECT IF(part_date < '2026-07-26', 'H1_0626_0725', 'H2_0726_now') AS half,
         area_id, group_id, character_id,
         COUNT(1) AS open_cnt
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
  GROUP BY IF(part_date < '2026-07-26', 'H1_0626_0725', 'H2_0726_now'),
           area_id, group_id, character_id
) t
GROUP BY half, open_cnt
ORDER BY half, open_cnt;

-- [3] 抓一个开通次数最多的角色, 把他的流水按时间打出来
--     一眼就能看出这些行是"重复购买"还是"购买 + 每日领奖"
SELECT event_time, part_date, area_id, group_id, character_id,
       money_type, reason, sub_reason, change_type,
       money_amount, before_amount, after_amount,
       detail, item_name_list, item_num_list
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
  AND character_id = 'PUT_A_HIGH_COUNT_CHARACTER_ID_HERE'   -- 从 [4] 取
ORDER BY event_time
LIMIT 200;

-- [4] 找出次数最多的几个角色, 供 [3] 使用
SELECT area_id, group_id, character_id, COUNT(1) AS open_cnt
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
GROUP BY area_id, group_id, character_id
ORDER BY open_cnt DESC
LIMIT 20;
