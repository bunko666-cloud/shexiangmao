# shexiangmao（台灣麝香貓）v0.1.0

![台灣麝香貓 shexiangmao Logo](docs/shexiangmao-logo.png)

![台灣麝香貓 shexiangmao Hero](docs/shexiangmao-hero.jpg)

PostgreSQL 19 裡的多維度計算。維度、成員、父子階層、量值和事實放在表裡，對外用 view 和 SQL 函式讀取。

這不是 Microsoft MDX，也不另做立方體伺服器。

## 物件

- 表：`shex_dimension`、`shex_member`、`shex_measure`、`shex_fact`、`shex_fact_member`
- view：`shex_children`、`shex_descendant`、`shex_fact_coordinate`、`shex_rollup`、`shex_slice`
- 函式：`shex_children`、`shex_rollup`、`shex_slice`、`shex_version`

`shex_rollup` 沿一個維度的父子關係，把成員及其子孫的事實加總到該成員。

`shex_slice` 目前只對到寫在該成員本身的事實，不會包含子孫。深入範例裡，切「北部」是 0 筆，切「台北」有資料。

## 安裝

把 `shexiangmao.so` 放到 PostgreSQL 19 的 `pkglibdir`，把 `shexiangmao.control` 和 `shexiangmao--0.1.0.sql` 放到 `sharedir/extension`，然後：

```sql
CREATE EXTENSION shexiangmao;
```

函式庫在 Rocky Linux 10、PostgreSQL 19.0、x86_64 上建置。`ldd` 沒有 OpenSSL。

## 深入範例

見 `examples/deeper.sql`。

- 銷售額合計 785，數量合計 104
- 地區銷售額：台灣 785，北部 520，中部 95，南部 170
- 時間銷售額：2026 為 785，第一季 640，第二季 145
- 通路銷售額：門市 495，線上 290

![地區與時間柱狀圖](docs/shexiangmao-region-time.png)

![商品與通路柱狀圖](docs/shexiangmao-product-channel.png)
