-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise5;
set search_path to exercise5;

-- Tao bang
create table sales
(
    sale_id     serial primary key,
    customer_id int not null,
    amount      numeric(10, 2),
    sale_date   date
);

-- Them du lieu mau (200 dong)
insert into sales (customer_id, amount, sale_date)
select (random() * 19 + 1)::int,
       (random() * 400 + 200)::numeric(10, 2),
       (current_date - (random() * 180)::int)
from generate_series(1, 200);

-- 1. Tạo Procedure calculate_total_sales(start_date DATE, end_date DATE, OUT total NUMERIC)
-- để tính tổng amount trong khoảng start_date đến end_date
create or replace procedure calculate_total_sales(
    start_date date,
    end_date date,
    out total numeric
)
    language plpgsql
as
$$
begin
    select sum(amount)
    into total
    from sales
    where sale_date between start_date and end_date;
end;
$$;

-- 2. Gọi Procedure với các ngày mẫu và hiển thị kết quả
do
$$
declare total numeric(10,2);
begin
    call calculate_total_sales('04-01-2026', '04-30-2026', total);
    raise notice 'Total sale on 04-2026 is %', total;
    call calculate_total_sales('03-01-2026', '03-31-2026', total);
    raise notice 'Total sale on 03-2026 is %', total;
    call calculate_total_sales('02-01-2026', '02-28-2026', total);
    raise notice 'Total sale on 02-2026 is %', total;
    call calculate_total_sales('01-01-2026', '01-31-2026', total);
    raise notice 'Total sale on 01-2026 is %', total;
    call calculate_total_sales('12-01-2025', '12-31-2026', total);
    raise notice 'Total sale on 12-2025 is %', total;
    call calculate_total_sales('11-01-2025', '11-30-2026', total);
    raise notice 'Total sale on 11-2025 is %', total;
end;
$$