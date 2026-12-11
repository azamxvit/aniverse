-- Только в вашем тестовом проекте после создания двух аккаунтов.
-- Замените UUID_A и UUID_B действительными UUID из Authentication > Users.
-- Выполняйте блок целиком в SQL Editor. Результат не сохраняется (ROLLBACK).
begin;
-- Создаем временные тестовые строки как пользователь A.
set local role authenticated;
select set_config('request.jwt.claim.sub', 'UUID_A', true);
insert into public.collections (id, name) values ('b7b5c755-c15d-4a27-997e-ec2e81f72c01', 'RLS demo temporary');
insert into public.favorites (anime_id) values (123456789) on conflict do nothing;
insert into public.collection_items (collection_id, anime_id) values ('b7b5c755-c15d-4a27-997e-ec2e81f72c01', 123456789);
-- A видит свою строку (1).
select count(*) as a_sees_own_collection from public.collections where id='b7b5c755-c15d-4a27-997e-ec2e81f72c01';
-- Переключаемся на пользователя B.
select set_config('request.jwt.claim.sub', 'UUID_B', true);
-- B должен получить 0 во всех трех проверках.
select count(*) as b_sees_a_collection from public.collections where id='b7b5c755-c15d-4a27-997e-ec2e81f72c01';
select count(*) as b_sees_a_item from public.collection_items where collection_id='b7b5c755-c15d-4a27-997e-ec2e81f72c01';
select count(*) as b_sees_a_favorite from public.favorites where user_id='UUID_A'::uuid and anime_id=123456789;
-- Проверка защиты UPDATE и DELETE: обе операции должны затронуть 0 строк.
update public.collections set name='forbidden' where id='b7b5c755-c15d-4a27-997e-ec2e81f72c01' returning id;
delete from public.collections where id='b7b5c755-c15d-4a27-997e-ec2e81f72c01' returning id;
-- Попытка записи в чужую подборку должна завершиться FK violation.
do $$ begin
  insert into public.collection_items (collection_id, anime_id) values ('b7b5c755-c15d-4a27-997e-ec2e81f72c01', 123456788);
  raise exception 'FAIL: B inserted into A collection';
exception when foreign_key_violation then raise notice 'PASS: foreign key blocks cross-owner insert'; end $$;
-- Подделка user_id должна завершиться RLS violation.
do $$ begin
  insert into public.favorites (user_id, anime_id) values ('UUID_A'::uuid, 123456788);
  raise exception 'FAIL: B inserted favorite for A';
exception when insufficient_privilege then raise notice 'PASS: RLS blocks forged owner'; end $$;
rollback;
