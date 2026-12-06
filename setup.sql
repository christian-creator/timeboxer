-- Timebox Planner: run this once in the Supabase SQL Editor.
-- It creates one table and locks it so each signed-in user can only see and change their own rows.

create table if not exists public.planner_docs (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  key        text        not null,            -- "board" for projects, or a date like 2026-12-06
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);

alter table public.planner_docs enable row level security;

drop policy if exists "Users manage their own planner docs" on public.planner_docs;
create policy "Users manage their own planner docs"
  on public.planner_docs
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.planner_docs to authenticated;
