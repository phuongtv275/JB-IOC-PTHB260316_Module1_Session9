-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise6;
set search_path to exercise6;

-- Tao bang
create table product
(
    product_id  serial primary key,
    name        varchar(100),
    price       numeric(10, 2),
    category_id int not null
);

-- Them du lieu mau (200 dong)
insert into product(name, price, category_id)
select
    'product_' || i,
    (random() * 300 +200)::numeric(10,2),
    (random() * 14 + 1):: int
from generate_series(1, 200) as i;

-- 1. Tạo Procedure update_product_price(p_category_id INT, p_increase_percent NUMERIC)
-- để tăng giá tất cả sản phẩm trong một category_id theo phần trăm
-- 2. Sử dụng biến để tính giá mới cho từng sản phẩm trong vòng lặp
create or replace procedure update_product_price(
    p_category_id int,
    p_increase_percent numeric(10,2)
)
language plpgsql
as
$$
    declare v_product record;
            v_new_price numeric(10,2);
    begin
        for v_product in (select * from product where category_id = p_category_id)
        loop
            v_new_price := v_product.price * (1 + p_increase_percent/100);

            update product p
            set price = v_new_price
            where p.product_id = v_product.product_id;
            end loop;
        raise notice 'Đã hoàn tất cập nhật giá cho category %', p_category_id;
    end;
$$;

-- 3. Thử gọi Procedure với các tham số mẫu và kiểm tra kết quả trong bảng Products
do
$$
begin
    call update_product_price(1, 5);
    call update_product_price(2, 7.5);
    call update_product_price(3, 10);
    call update_product_price(4, 15);
end;
$$