-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise1;
set search_path to exercise1;

-- Tao bang
create table orders
(
    order_id     serial primary key,
    customer_id  int not null,
    order_date   date,
    total_amount numeric(10, 2)
);

-- Them du lieu mau (50000 dong)
insert into orders(customer_id, order_date, total_amount)
select random(1, 15),
       current_date - (random(0, 365)),
       random(500, 2000)
from generate_series(1, 50000);

-- 1. Tạo một B-Tree Index trên cột customer_id
create index idx_orders_customer_id on orders (customer_id);
-- 2. Thực hiện truy vấn SELECT * FROM Orders WHERE customer_id = X; trước và sau khi tạo Index, so sánh thời gian thực hiện
explain analyze
select *
from orders
where customer_id = 3;

-- result:
-- Bitmap Heap Scan on orders  (cost=37.73..397.75 rows=3282 width=17) (actual time=0.159..0.812 rows=3378.00 loops=1)
--   Recheck Cond: (customer_id = 3)
--   Heap Blocks: exact=319
--   Buffers: shared hit=319 read=5
--   ->  Bitmap Index Scan on idx_orders_customer_id  (cost=0.00..36.90 rows=3282 width=0) (actual time=0.121..0.121 rows=3378.00 loops=1)
--         Index Cond: (customer_id = 3)
--         Index Searches: 1
--         Buffers: shared read=5
-- Planning:
--   Buffers: shared hit=34 read=1
-- Planning Time: 0.357 ms
-- Execution Time: 0.914 ms
