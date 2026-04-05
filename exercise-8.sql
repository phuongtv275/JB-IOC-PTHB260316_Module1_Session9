-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise8;
set search_path to exercise8;

-- Tao bang
create table customers
(
    customer_id serial primary key,
    name        varchar(100),
    total_spent numeric(10, 2) default 0
);

create table orders
(
    order_id     serial primary key,
    customer_id  int references customers (customer_id),
    total_amount numeric(10, 2) default 0
);

-- Them du lieu mau (10 dong)
insert into customers (name)
select 'customer_' || i
from generate_series(1, 10) as i;

-- 1. Tạo Procedure add_order_and_update_customer(p_customer_id INT, p_amount NUMERIC) để:
-- a. Thêm đơn hàng mới vào bảng Orders
-- b. Cập nhật total_spent trong bảng Customers
-- 2. Sử dụng biến và xử lý điều kiện để đảm bảo khách hàng tồn tại
-- 3. Sử dụng EXCEPTION để báo lỗi nếu thêm đơn hàng thất bại
-- 4. Gọi Procedure với tham số mẫu và kiểm tra kết quả trên cả hai bảng
create or replace procedure add_order_and_update_customer(
    p_customer_id int,
    p_amount numeric
)
    language plpgsql
as
$$
begin
    insert into orders (customer_id, total_amount)
    values (p_customer_id, p_amount);

    update customers
    set total_spent = total_spent + p_amount
    where customer_id = p_customer_id;

    raise notice 'Đã thêm thành công đơn hàng trị giá % cho khách hàng ID %', p_amount, p_customer_id;

exception
    when foreign_key_violation then
        raise notice 'Lỗi: Khách hàng không tồn tại trong hệ thống!';
    when others then
        raise notice 'giao dịch thất bại: %', sqlerrm;
end;
$$;

do
$$
begin
    call add_order_and_update_customer(1, 100);
    call add_order_and_update_customer(1, 300);
    call add_order_and_update_customer(2, 150);
    call add_order_and_update_customer(1, 200);
    call add_order_and_update_customer(3, 1100);
    call add_order_and_update_customer(4, 1500);
    call add_order_and_update_customer(2, 300);
    call add_order_and_update_customer(5, 1200);
end;
$$