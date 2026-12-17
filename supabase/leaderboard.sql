-- Memory Poker leaderboard
-- Paste this whole file into Supabase: Dashboard -> SQL Editor -> New query -> Run.
-- Players have no login: each phone gets a random device id (kept secret on the phone) and a display name.
-- The app only ever talks to the three functions below; the tables themselves are closed to the public.

create table if not exists public.players (
  device_id  uuid primary key,
  name       text not null check (char_length(name) between 2 and 16),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  device_id   uuid not null references public.players(device_id) on delete cascade,
  mode        text not null check (mode in ('score','streak')),
  score       integer not null check (score >= 0),
  stage       integer not null check (stage between 1 and 500),
  best_streak integer not null default 0 check (best_streak >= 0),
  app_version text,
  created_at  timestamptz not null default now()
);
create index if not exists scores_mode_score_idx  on public.scores (mode, score desc);
create index if not exists scores_mode_streak_idx on public.scores (mode, best_streak desc);
create index if not exists scores_mode_day_idx    on public.scores (mode, created_at);
create index if not exists scores_device_idx      on public.scores (device_id, created_at desc);

-- Closed to direct access: no policies = nobody can read or write the tables with the public key.
alter table public.players enable row level security;
alter table public.scores  enable row level security;

-- Submit one finished run. Returns the player's rank today and all time.
create or replace function public.submit_score(
  p_device uuid, p_name text, p_mode text, p_score integer, p_stage integer, p_streak integer, p_version text default null
) returns json
language plpgsql security definer set search_path = public as $$
declare
  v_name text := btrim(regexp_replace(coalesce(p_name,''), '[<>&"''\\[:cntrl:]]', '', 'g')); -- any letters (Thai too), no markup
  v_max  integer;
begin
  if p_mode not in ('score','streak') then raise exception 'bad mode'; end if;
  if char_length(v_name) < 2 or char_length(v_name) > 16 then raise exception 'bad name'; end if;
  if p_stage < 1 or p_stage > 500 or p_score < 0 or p_streak < 0 then raise exception 'bad values'; end if;
  -- simple sanity caps: the most a run of this many stages could possibly score
  v_max := case when p_mode = 'score' then p_stage * 8 * 700 else p_stage * 6 * (40 + 5 * greatest(p_streak, 1)) + 20000 end;
  if p_score > v_max then raise exception 'score not possible'; end if;
  if p_mode = 'streak' and p_streak > p_stage * 6 + 6 then raise exception 'streak not possible'; end if;
  -- at most one submit every 5 seconds per phone
  if exists (select 1 from scores where device_id = p_device and created_at > now() - interval '5 seconds') then
    raise exception 'too fast';
  end if;

  insert into players(device_id, name) values (p_device, v_name)
    on conflict (device_id) do update set name = excluded.name, updated_at = now();
  insert into scores(device_id, mode, score, stage, best_streak, app_version)
    values (p_device, p_mode, p_score, p_stage, p_streak, left(p_version, 20));

  return json_build_object(
    'today',   (select rank from public.leaderboard_rows(p_mode, 'today', p_device) where is_me),
    'alltime', (select rank from public.leaderboard_rows(p_mode, 'all',   p_device) where is_me)
  );
end $$;

-- Every player's best run for a mode and period, ranked.
-- Score mode ranks by score; Streak mode ranks by best streak, then score.
create or replace function public.leaderboard_rows(p_mode text, p_period text, p_device uuid default null)
returns table(rank bigint, name text, score integer, stage integer, best_streak integer, is_me boolean)
language sql stable security definer set search_path = public as $$
  with runs as (
    select s.*, row_number() over (
      partition by s.device_id
      order by case when p_mode = 'streak' then s.best_streak else s.score end desc, s.score desc, s.created_at
    ) as n
    from scores s
    where s.mode = p_mode
      and (p_period = 'all' or s.created_at >= date_trunc('day', now() at time zone 'utc') at time zone 'utc')
  )
  select rank() over (order by case when p_mode = 'streak' then r.best_streak else r.score end desc, r.score desc) as rank,
         p.name, r.score, r.stage, r.best_streak, (r.device_id = p_device) as is_me
  from runs r join players p on p.device_id = r.device_id
  where r.n = 1
$$;

-- What the leaderboard screen shows: the top N, plus the player's own row if it is outside the top N.
create or replace function public.get_leaderboard(p_mode text, p_period text, p_device uuid default null, p_limit integer default 50)
returns table(rank bigint, name text, score integer, stage integer, best_streak integer, is_me boolean)
language sql stable security definer set search_path = public as $$
  (select * from public.leaderboard_rows(p_mode, p_period, p_device) order by 1 limit least(greatest(p_limit, 1), 100))
  union
  (select * from public.leaderboard_rows(p_mode, p_period, p_device) where is_me)
  order by 1
$$;

-- Only the two public functions can be called from the app.
revoke all on function public.leaderboard_rows(text, text, uuid) from public, anon, authenticated;
grant execute on function public.submit_score(uuid, text, text, integer, integer, integer, text) to anon, authenticated;
grant execute on function public.get_leaderboard(text, text, uuid, integer) to anon, authenticated;
