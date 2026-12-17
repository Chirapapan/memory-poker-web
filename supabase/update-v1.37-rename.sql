-- Memory Poker v1.37: lets players rename themselves straight away.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
create or replace function public.set_name(p_device uuid, p_name text)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_name text := btrim(regexp_replace(coalesce(p_name,''), '[<>&"''\\[:cntrl:]]', '', 'g'));
begin
  if char_length(v_name) < 2 or char_length(v_name) > 16 then raise exception 'bad name'; end if;
  update players set name = v_name, updated_at = now() where device_id = p_device;
end $$;
grant execute on function public.set_name(uuid, text) to anon, authenticated;
