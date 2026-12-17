-- Memory Poker v1.38: daily leaderboard with rewards for the top 3.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run. Safe to run again.
-- A "day" is a UTC day (resets at 01:00 Danish time in winter, 02:00 in summer).

-- Rankings for any one day (or all time when p_day is null).
create or replace function public.day_rows(p_mode text, p_day date, p_device uuid default null)
returns table(rank bigint, name text, score integer, stage integer, best_streak integer, is_me boolean, device_id uuid)
language sql stable security definer set search_path = public as $$
  with runs as (
    select s.*, row_number() over (
      partition by s.device_id
      order by case when p_mode = 'streak' then s.best_streak else s.score end desc, s.score desc, s.created_at
    ) as n
    from scores s
    where s.mode = p_mode
      and (p_day is null or (s.created_at at time zone 'utc')::date = p_day)
  )
  select rank() over (order by case when p_mode = 'streak' then r.best_streak else r.score end desc, r.score desc) as rank,
         p.name, r.score, r.stage, r.best_streak, (r.device_id = p_device) as is_me, r.device_id
  from runs r join players p on p.device_id = r.device_id
  where r.n = 1
$$;

-- Old name kept so older app versions keep working: 'today' = today's UTC day, 'all' = all time.
create or replace function public.leaderboard_rows(p_mode text, p_period text, p_device uuid default null)
returns table(rank bigint, name text, score integer, stage integer, best_streak integer, is_me boolean)
language sql stable security definer set search_path = public as $$
  select rank, name, score, stage, best_streak, is_me
  from public.day_rows(p_mode, case when p_period = 'all' then null else (now() at time zone 'utc')::date end, p_device)
$$;

-- Yesterday's top 3 for the "Yesterday" line under the leaderboard.
create or replace function public.get_winners(p_mode text)
returns table(rank bigint, name text, score integer, best_streak integer)
language sql stable security definer set search_path = public as $$
  select rank, name, score, best_streak
  from public.day_rows(p_mode, (now() at time zone 'utc')::date - 1, null)
  where rank <= 3 order by rank, name
$$;

-- Each reward can be collected once per phone, mode and day.
create table if not exists public.reward_claims (
  device_id  uuid not null,
  mode       text not null check (mode in ('score','streak')),
  day        date not null,
  rank       integer not null check (rank between 1 and 3),
  claimed_at timestamptz not null default now(),
  primary key (device_id, mode, day)
);
alter table public.reward_claims enable row level security;

-- Called when the game starts: finds top-3 places from the last 7 finished days that this phone
-- hasn't collected yet, marks them collected and returns them. The game turns ranks into items.
create or replace function public.claim_rewards(p_device uuid)
returns table(mode text, day date, rank integer)
language plpgsql security definer set search_path = public as $$
declare d date; m text; r bigint;
begin
  for d in select generate_series((now() at time zone 'utc')::date - 7, (now() at time zone 'utc')::date - 1, interval '1 day')::date loop
    foreach m in array array['streak','score'] loop
      select x.rank into r from public.day_rows(m, d, p_device) x where x.is_me;
      if r is not null and r <= 3 then
        insert into reward_claims(device_id, mode, day, rank) values (p_device, m, d, r)
          on conflict do nothing;
        if found then mode := m; day := d; rank := r; return next; end if;
      end if;
      r := null;
    end loop;
  end loop;
end $$;

revoke all on function public.day_rows(text, date, uuid) from public, anon, authenticated;
revoke all on function public.leaderboard_rows(text, text, uuid) from public, anon, authenticated;
grant execute on function public.get_winners(text) to anon, authenticated;
grant execute on function public.claim_rewards(uuid) to anon, authenticated;
