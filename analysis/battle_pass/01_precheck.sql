-- ============================================================
-- 战令(特享豪礼)开通统计 —— 跑正式口径前的 4 个校验
-- 表: dw.cqsjws_money_glog   维度: area_id + group_id
-- 这几个必须先跑, 结果决定 02 用哪个版本
-- ============================================================

-- [1] 看明细长什么样: 一次开通到底写了几行日志、detail 的实际格式
SELECT event_time, area_id, group_id, mid, character_id,
       money_type, reason, sub_reason, change_type, money_amount,
       detail, item_name_list, item_num_list
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
LIMIT 30;

-- [2] detail 取值分布: 如果出现 texianghaoli1 / _2 / _3 这类后缀,
--     说明战令是"三档", 那"开通3次"= 三档都买 -> 必须用 02 的 B 版(按档位去重)
SELECT detail, COUNT(1) AS cnt
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
GROUP BY detail
ORDER BY cnt DESC
LIMIT 50;

-- [3] reason / sub_reason / change_type 分布:
--     确认哪一类才是"购买开通", 排除领奖励、退款、GM 补发等同样带 texianghaoli 的行
SELECT reason, sub_reason, change_type, money_type, COUNT(1) AS cnt
FROM dw.cqsjws_money_glog
WHERE part_date >= '2026-06-26'
  AND detail LIKE '%texianghaoli%'
GROUP BY reason, sub_reason, change_type, money_type
ORDER BY cnt DESC
LIMIT 50;

-- [4] 开通次数分布 + 上限体检:
--     战令一般最多开通 3 次。若这里出现大量 open_cnt >= 4,
--     说明 LIKE 把非开通行(每日领取/结算)也捞进来了, 回到 [3] 加过滤条件
SELECT open_cnt, COUNT(1) AS user_cnt
FROM (
  SELECT area_id, group_id, character_id, COUNT(1) AS open_cnt
  FROM dw.cqsjws_money_glog
  WHERE part_date >= '2026-06-26'
    AND detail LIKE '%texianghaoli%'
  GROUP BY area_id, group_id, character_id
) t
GROUP BY open_cnt
ORDER BY open_cnt;
