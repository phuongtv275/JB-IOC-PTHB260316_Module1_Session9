-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise7;
set search_path to exercise7;

-- Tao bang
create table customers
(
    customer_id serial primary key,
    name        varchar(100),
    email       varchar(100)
);

create table orders
(
    order_id    serial primary key,
    customer_id int references customers (customer_id),
    amount      numeric(10, 2),
    order_date  date
);

-- Them du lieu mau (10 dong)
insert into customers (name, email)
select 'customer_' || i,
       'customer_' || i || '@gmail.com'
from generate_series(1, 10) as i;

-- 20 dong
insert into orders(customer_id, amount, order_date)
select (random() * 9 + 1)::int,
       (random() * 300 + 200)::numeric(10, 2),
       (current_date - (random() * 365)::int)
from generate_series(1, 20);

-- 1. Tạo Procedure add_order(p_customer_id INT, p_amount NUMERIC) để thêm đơn hàng
-- 2. Kiểm tra nếu customer_id không tồn tại trong bảng Customers, sử dụng RAISE EXCEPTION để báo lỗi
-- 3. Nếu khách hàng tồn tại, thêm bản ghi mới vào bảng Orders
create or replace procedure add_order(
    p_customer_id int,
    p_amount numeric(10, 2)
)
    language plpgsql
as
$$
begin
    insert into orders(customer_id, amount, order_date)
    values (p_customer_id, p_amount, now());
    raise notice 'Đã thêm thành công đơn hàng trị giá % cho khách hàng ID %', p_amount, p_customer_id;
exception
    when foreign_key_violation then
        raise notice 'Lỗi: Khách hàng không tồn tại trong hệ thống!';
end;
$$;

do
$$
begin
    call add_order(11, 600);
end;
$$