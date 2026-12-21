-- Family planner: database setup.
-- Paste this whole file into Supabase → SQL Editor → New query, and click Run.
-- It's safe to run again later (for example after an update to this file).
--
-- How the security works:
--   * The tables have row-level security switched ON and no policies, so the public
--     key in config.js can't read or write them directly.
--   * The website only calls the three functions below. Each one checks the family
--     password against a scrambled (bcrypt) copy stored in the database before doing anything.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.events (
  id          text primary key,
  data        jsonb not null,
  updated_at  timestamptz not null default now()
);
alter table public.events enable row level security;

create table if not exists public.family_settings (
  id             int primary key default 1 check (id = 1),
  password_hash  text not null
);
alter table public.family_settings enable row level security;

-- Checks the password; slows down wrong guesses.
create or replace function public._check_pw(p text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if p is null or not exists (
    select 1 from public.family_settings s where s.password_hash = crypt(p, s.password_hash)
  ) then
    perform pg_sleep(1);
    raise exception 'wrong password' using errcode = '28P01';
  end if;
end $$;
revoke all on function public._check_pw(text) from public, anon, authenticated;

create or replace function public.list_events(p_password text)
returns table(id text, data jsonb)
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform public._check_pw(p_password);
  return query select e.id, e.data from public.events e;
end $$;

create or replace function public.save_event(p_password text, p_id text, p_data jsonb)
returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform public._check_pw(p_password);
  if p_id is null or length(p_id) > 64 or jsonb_typeof(p_data) <> 'object'
     or pg_column_size(p_data) > 20000 then
    raise exception 'event too large or malformed' using errcode = '22023';
  end if;
  insert into public.events as e (id, data, updated_at) values (p_id, p_data, now())
  on conflict on constraint events_pkey do update set data = excluded.data, updated_at = now();
end $$;

create or replace function public.delete_event(p_password text, p_id text)
returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform public._check_pw(p_password);
  delete from public.events e where e.id = p_id;
end $$;

revoke all on function public.list_events(text), public.save_event(text, text, jsonb),
  public.delete_event(text, text) from public;
grant execute on function public.list_events(text), public.save_event(text, text, jsonb),
  public.delete_event(text, text) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- SET THE FAMILY PASSWORD
-- Change the words in quotes below to your own password, then run this file.
-- To change the password later, edit it here and run just this statement again;
-- each phone will then ask for the new one.
-- Use something long, like four random words: anyone with the website link
-- AND the password can see and change the calendar.
-- ---------------------------------------------------------------------------
do $$
declare
  new_password text := 'CHANGE-ME';   -- ← put your family password between the quotes
begin
  if new_password like 'CHANGE-ME%' or length(new_password) < 10 then
    raise exception 'Set your family password (at least 10 characters) on the new_password line near the bottom of this script, then run it again.';
  end if;
  insert into public.family_settings (id, password_hash)
  values (1, extensions.crypt(new_password, extensions.gen_salt('bf')))
  on conflict (id) do update set password_hash = excluded.password_hash;
end $$;
