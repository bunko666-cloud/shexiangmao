-- 麝香貓深入範例。先 CREATE EXTENSION shexiangmao;
-- 維度：時間、地區、商品、通路。量值：銷售額、數量。

INSERT INTO shexiangmao.shex_dimension (dimension_name) VALUES ('時間'), ('地區'), ('商品'), ('通路');
INSERT INTO shexiangmao.shex_measure (measure_name) VALUES ('銷售額'), ('數量');

INSERT INTO shexiangmao.shex_member (dimension_name, member_name, parent_name) VALUES
 ('時間', '2026', NULL),
 ('時間', '第一季', '2026'),
 ('時間', '第二季', '2026'),
 ('時間', '1月', '第一季'),
 ('時間', '2月', '第一季'),
 ('時間', '3月', '第一季'),
 ('時間', '4月', '第二季'),
 ('地區', '台灣', NULL),
 ('地區', '北部', '台灣'),
 ('地區', '中部', '台灣'),
 ('地區', '南部', '台灣'),
 ('地區', '台北', '北部'),
 ('地區', '新北', '北部'),
 ('地區', '桃園', '北部'),
 ('地區', '台中', '中部'),
 ('地區', '高雄', '南部'),
 ('地區', '台南', '南部'),
 ('商品', '全部商品', NULL),
 ('商品', '飲品', '全部商品'),
 ('商品', '食品', '全部商品'),
 ('商品', '咖啡', '飲品'),
 ('商品', '茶', '飲品'),
 ('商品', '餅乾', '食品'),
 ('通路', '全部通路', NULL),
 ('通路', '門市', '全部通路'),
 ('通路', '線上', '全部通路');

CREATE TEMP TABLE sample_fact (
  n int,
  month text,
  city text,
  product text,
  channel text,
  amount numeric,
  qty numeric
);
INSERT INTO sample_fact VALUES
 (1, '1月', '台北', '咖啡', '門市', 120, 12),
 (2, '1月', '台北', '茶', '線上', 40, 8),
 (3, '1月', '新北', '咖啡', '門市', 80, 7),
 (4, '1月', '桃園', '餅乾', '門市', 50, 10),
 (5, '2月', '台北', '咖啡', '線上', 90, 9),
 (6, '2月', '新北', '茶', '門市', 30, 6),
 (7, '2月', '台中', '咖啡', '門市', 70, 5),
 (8, '2月', '高雄', '餅乾', '線上', 60, 12),
 (9, '3月', '台南', '茶', '門市', 45, 9),
 (10, '3月', '桃園', '咖啡', '線上', 55, 4),
 (11, '4月', '台北', '餅乾', '門市', 35, 7),
 (12, '4月', '高雄', '咖啡', '門市', 65, 6),
 (13, '4月', '台中', '茶', '線上', 25, 5),
 (14, '4月', '新北', '餅乾', '線上', 20, 4);

INSERT INTO shexiangmao.shex_fact (measure_name, amount)
SELECT '銷售額', amount FROM sample_fact ORDER BY n;
INSERT INTO shexiangmao.shex_fact (measure_name, amount)
SELECT '數量', qty FROM sample_fact ORDER BY n;

INSERT INTO shexiangmao.shex_fact_member (fact_id, dimension_name, member_name)
SELECT s.n, d.dimension_name, d.member_name
FROM sample_fact s
CROSS JOIN LATERAL (VALUES
  ('時間', s.month),
  ('地區', s.city),
  ('商品', s.product),
  ('通路', s.channel)
) AS d(dimension_name, member_name);

INSERT INTO shexiangmao.shex_fact_member (fact_id, dimension_name, member_name)
SELECT s.n + 14, d.dimension_name, d.member_name
FROM sample_fact s
CROSS JOIN LATERAL (VALUES
  ('時間', s.month),
  ('地區', s.city),
  ('商品', s.product),
  ('通路', s.channel)
) AS d(dimension_name, member_name);
