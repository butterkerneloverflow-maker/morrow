-- morrow: 일정·할 일·태그를 저장하는 테이블 (Supabase → SQL Editor에 붙여넣고 Run)
create table if not exists public.items (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind       text not null check (kind in ('event', 'task', 'meta')),
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, kind, id)
);

-- 본인 행만 읽고 쓰기
alter table public.items enable row level security;
drop policy if exists "items_select_own" on public.items;
drop policy if exists "items_insert_own" on public.items;
drop policy if exists "items_update_own" on public.items;
drop policy if exists "items_delete_own" on public.items;
create policy "items_select_own" on public.items for select to authenticated using (auth.uid() = user_id);
create policy "items_insert_own" on public.items for insert to authenticated with check (auth.uid() = user_id);
create policy "items_update_own" on public.items for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "items_delete_own" on public.items for delete to authenticated using (auth.uid() = user_id);
grant select, insert, update, delete on public.items to authenticated;

-- 다른 기기에서 바꾼 내용이 실시간으로 반영되게
do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;
