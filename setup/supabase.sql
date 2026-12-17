-- Level Up 6.0: run in your own Supabase project's SQL Editor.
-- No personal data or credentials in this migration.
create table if not exists public.level_up_state (
 user_id uuid primary key references auth.users(id) on delete cascade,
 snapshot jsonb not null check (jsonb_typeof(snapshot) = 'object'),
 revision bigint not null default 1 check (revision > 0),
 updated_at timestamptz not null default now()
);
alter table public.level_up_state enable row level security;
revoke all on public.level_up_state from anon, authenticated;
grant select, insert, update on public.level_up_state to authenticated;
drop policy if exists level_up_read_own on public.level_up_state;
drop policy if exists level_up_insert_own on public.level_up_state;
drop policy if exists level_up_update_own on public.level_up_state;
create policy level_up_read_own on public.level_up_state for select to authenticated using ((select auth.uid()) = user_id);
create policy level_up_insert_own on public.level_up_state for insert to authenticated with check ((select auth.uid()) = user_id);
create policy level_up_update_own on public.level_up_state for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
-- Optional Web Push subscriptions. Only the signed-in owner can access them.
create table if not exists public.level_up_push (
 user_id uuid not null references auth.users(id) on delete cascade,
 endpoint text not null,
 subscription jsonb not null,
 reminder_time time not null default '08:00',
 timezone text not null default 'Europe/Amsterdam',
 last_sent date,
 primary key(user_id, endpoint)
);
alter table public.level_up_push enable row level security;
revoke all on public.level_up_push from anon, authenticated;
grant select, insert, update, delete on public.level_up_push to authenticated;
drop policy if exists level_up_push_own on public.level_up_push;
create policy level_up_push_own on public.level_up_push for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
