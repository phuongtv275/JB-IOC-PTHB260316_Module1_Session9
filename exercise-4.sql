-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise4;
set search_path to exercise4;

-- Tao bang
create table sales
(
    sale_id  serial primary key,
    customer_id int not null,
    product_id int not null,
    sale_date date,
    amount numeric(10,2)
);

-- Them du lieu mau (200 dong)
insert into sales(customer_id, product_id, sale_date, amount)
select
    (random() * 14 + 1)::int,
    (random() * 14 + 1)::int,
    (current_date - (random()*365)::int),
    (random() * 40 + 80)::numeric(10,2) /*80-120*/
from generate_series(1,200);

-- 1. Tạo View CustomerSales tổng hợp tổng amount theo từng customer_id
create or replace view vw_customer_sales
as
    select customer_id, sum(amount) as total_amount
    from sales
    group by customer_id;

-- 2. Viết truy vấn SELECT * FROM CustomerSales WHERE total_amount > 1000; để xem khách hàng mua nhiều
select * from vw_customer_sales where total_amount > 1000;

-- 3. Thử cập nhật một bản ghi qua View và quan sát kết quả
update vw_customer_sales
set customer_id = 0
where customer_id = 1;

/*Không thể update giá trị trong view bởi vì view được tạo nên bằng câu lệnh Group by*/