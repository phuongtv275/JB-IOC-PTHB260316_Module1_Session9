-- Tao database
create database module1_session9;

-- Tao schema
create schema exercise2;
set search_path to exercise2;

-- Tao bang
create table users
(
    user_id  serial primary key,
    email    varchar(255) not null,
    username varchar(100) not null
);

-- Them du lieu mau (50000 dong)
insert into users (email, username)
select
    'user' || i || '@test.com',
    'user_' || i
from generate_series(1, 50000) as i;

-- Them du lieu target
insert into users (email, username)
values ('example@example.com', 'example_user');

-- 1. Tạo Hash Index trên cột email
create index idx_users_email_hash on users using hash (email);
-- 2. Viết truy vấn SELECT * FROM Users WHERE email = 'example@example.com'; và kiểm tra kế hoạch thực hiện bằng EXPLAIN
explain analyze select * from users where email = 'example@example.com';

-- Result:
-- Index Scan using idx_users_email_hash on users  (cost=0.00..8.02 rows=1 width=32) (actual time=0.013..0.014 rows=1.00 loops=1)
--   Index Cond: ((email)::text = 'example@example.com'::text)
--   Index Searches: 1
--   Buffers: shared hit=2
-- Planning Time: 0.086 ms
-- Execution Time: 0.026 ms
