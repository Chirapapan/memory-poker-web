-- Memory Poker v1.42: "Delete my data" in Settings.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run. Safe to run again.
-- Creates the function only; running this file deletes nothing.
-- Deletes one player's name, scores and reward history. Only a phone that knows its own secret id can do it.
create or replace function public.delete_player(p_device uuid)
returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from reward_claims where device_id = p_device;
  delete from scores        where device_id = p_device;
  delete from players       where device_id = p_device;
end $$;
revoke all on function public.delete_player(uuid) from public;
grant execute on function public.delete_player(uuid) to anon, authenticated;
