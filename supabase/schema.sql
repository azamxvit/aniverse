-- Запускайте один раз в новом проекте через SQL Editor.
begin; -- Все изменения схемы применяются одной транзакцией.

-- Избранное: личный список идентификаторов аниме.
create table public.favorites (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  anime_id integer not null check (anime_id > 0), -- MAL ID из Jikan.
  created_at timestamptz not null default now(), -- Время сохранения на сервере.
  primary key (user_id, anime_id) -- Запрет дубликатов у одного пользователя.
);

-- Подборки: отдельные именованные списки пользователя.
create table public.collections (
  id uuid primary key default gen_random_uuid(), -- UUID создаёт PostgreSQL.
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 60),
  created_at timestamptz not null default now(),
  unique (id, user_id), -- Нужен составной внешний ключ ниже.
  unique (user_id, name) -- Запрет одинаковых названий у владельца.
);
create index collections_user_idx on public.collections(user_id);

-- Связь многие-ко-многим между подборками и аниме.
create table public.collection_items (
  collection_id uuid not null,
  user_id uuid not null default auth.uid(),
  anime_id integer not null check (anime_id > 0),
  created_at timestamptz not null default now(),
  primary key (collection_id, anime_id), -- Без повторов в одной подборке.
  foreign key (collection_id, user_id) references public.collections(id, user_id) on delete cascade
  -- Оба поля должны совпасть: нельзя добавить запись в чужую подборку.
);
create index collection_items_user_idx on public.collection_items(user_id);

-- Включаем серверную проверку каждой строки.
alter table public.favorites enable row level security;
alter table public.collections enable row level security;
alter table public.collection_items enable row level security;

-- Убираем у API-ролей все исходные права на эти таблицы.
revoke all on public.favorites, public.collections, public.collection_items from anon, authenticated, public;
-- Выдаём только необходимые операции; UPDATE нужен только для переименования.
grant select, insert, delete on public.favorites, public.collections, public.collection_items to authenticated;
grant update (name) on public.collections to authenticated;

-- USING проверяет доступ к существующим строкам; WITH CHECK — к новым.
create policy favorites_select on public.favorites for select to authenticated using ((select auth.uid()) = user_id);
create policy favorites_insert on public.favorites for insert to authenticated with check ((select auth.uid()) = user_id);
create policy favorites_delete on public.favorites for delete to authenticated using ((select auth.uid()) = user_id);

create policy collections_select on public.collections for select to authenticated using ((select auth.uid()) = user_id);
create policy collections_insert on public.collections for insert to authenticated with check ((select auth.uid()) = user_id);
create policy collections_update on public.collections for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy collections_delete on public.collections for delete to authenticated using ((select auth.uid()) = user_id);

create policy items_select on public.collection_items for select to authenticated using ((select auth.uid()) = user_id);
create policy items_insert on public.collection_items for insert to authenticated with check ((select auth.uid()) = user_id);
create policy items_delete on public.collection_items for delete to authenticated using ((select auth.uid()) = user_id);
commit; -- Подтверждаем транзакцию.
