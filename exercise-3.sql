-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise3;
set search_path to exercise3;

-- Tao bang
create table products
(
    product_id  serial primary key,
    category_id int not null,
    price numeric(10,2),
    stock_quantity int
);

-- Them du lieu mau (50000 dong)
insert into products(category_id, price, stock_quantity)
select
    (random() * 14 + 1)::int,
    (random() * 1000 + 500)::numeric(10,2),
    (random()* 20)::int
from generate_series(1, 50000);

-- 1. Tạo Clustered Index trên cột category_id
create index idx_product_category_id on products (category_id);
cluster products using idx_product_category_id;

-- 2. Tạo Non-clustered Index trên cột price
create index idx_product_price on products (price);

-- 3. Thực hiện truy vấn SELECT * FROM Products WHERE category_id = X ORDER BY price; và giải thích cách Index hỗ trợ tối ưu
explain analyze
select * from products
where category_id = 5
order by price;

-- Result:
-- Sort  (cost=600.82..609.24 rows=3368 width=18) (actual time=0.957..1.068 rows=3307.00 loops=1)
--   Sort Key: price
--   Sort Method: quicksort  Memory: 226kB
--   Buffers: shared hit=22 read=5
--   ->  Bitmap Heap Scan on products  (cost=42.39..403.49 rows=3368 width=18) (actual time=0.133..0.333 rows=3307.00 loops=1)
--         Recheck Cond: (category_id = 5)
--         Heap Blocks: exact=22
--         Buffers: shared hit=22 read=5
--         ->  Bitmap Index Scan on idx_product_category_id  (cost=0.00..41.55 rows=3368 width=0) (actual time=0.119..0.119 rows=3307.00 loops=1)
--               Index Cond: (category_id = 5)
--               Index Searches: 1
--               Buffers: shared read=5
-- Planning:
--   Buffers: shared hit=53 read=3
-- Planning Time: 0.597 ms
-- Execution Time: 1.216 ms
