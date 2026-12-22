-- Memory Poker v1.43: leaderboard names are random only (Shuffle button), so players can't publish their own text.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run. Safe to run again.
-- Also replaces names that players typed earlier with random ones. Scores stay as they are.

-- Returns the name if it is one of the game's own random names; anything else becomes a random name for that phone.
-- Keep the two word lists the same as NAME_A and NAME_B in www/index.html.
create or replace function public.player_name(p_device uuid, p_name text)
returns text
language plpgsql immutable set search_path = public as $$
declare
  a text[] := array['Lucky','Sharp','Quiet','Bold','Clever','Swift','Sly','Royal','Wild','Calm','Brave','Sunny','Witty','Cosmic'];
  b text[] := array['Ace','King','Queen','Jack','Joker','Dealer','Bluffer','Shark','Flush','Spade','Heart','Club','Diamond','Owl'];
  h bigint := ('x' || substr(md5(p_device::text), 1, 8))::bit(32)::bigint;
begin
  if p_name ~ ('^(' || array_to_string(a, '|') || ')(' || array_to_string(b, '|') || ')[1-9][0-9]$') then return p_name; end if;
  return a[1 + h % 14] || b[1 + (h / 14) % 14] || (10 + (h / 196) % 90);
end $$;
revoke all on function public.player_name(uuid, text) from public, anon, authenticated;

create or replace function public.submit_score(
  p_device uuid, p_name text, p_mode text, p_score integer, p_stage integer, p_streak integer, p_version text default null
) returns json
language plpgsql security definer set search_path = public as $$
declare
  v_name text := public.player_name(p_device, p_name); -- random names only, never typed text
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

create or replace function public.set_name(p_device uuid, p_name text)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_name text := public.player_name(p_device, p_name); -- random names only, never typed text
begin
  if char_length(v_name) < 2 or char_length(v_name) > 16 then raise exception 'bad name'; end if;
  update players set name = v_name, updated_at = now() where device_id = p_device;
end $$;

update public.players set name = public.player_name(device_id, name)
  where name is distinct from public.player_name(device_id, name);
