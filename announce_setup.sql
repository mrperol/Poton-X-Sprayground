-- Poton x Sprayground: announcement bar text (editable from admin)
-- Run once in Supabase > SQL Editor (after launch_setup.sql).

alter table private.launch add column if not exists announce text;
update private.launch
   set announce = '**SPRAYGROUND EXHIBITION 2026** · 1–13 DEC · LOKALIC ★ GAME ONLINE UNTIL **13 DEC 2026**'
 where id = 1 and announce is null;

-- game reads lock state + server time + announcement
create or replace function public.launch_info() returns json
language sql security definer set search_path = public, private as $$
  select json_build_object('locked', l.locked, 'open_at', l.open_at, 'now', now(), 'announce', l.announce)
  from private.launch l where l.id = 1;
$$;

-- admin only: set announcement text ('' hides the bar)
create or replace function public.admin_set_announce(p_pass text, p_text text)
returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform public.admin_check(p_pass);
  update private.launch set announce = left(coalesce(p_text, ''), 300), updated_at = now() where id = 1;
end $$;

grant execute on function public.launch_info() to anon, authenticated;
grant execute on function public.admin_set_announce(text, text) to anon, authenticated;
