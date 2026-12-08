-- GOLD BARBER • TUDO EM UM SÓ (pode rodar mais de uma vez, não estraga nada)
-- Cole TUDO no SQL Editor do Supabase e clique em RUN.

-- vezes que cada barbeiro foi Barbeiro Destaque
alter table public.barbers add column if not exists wins integer not null default 0;

-- escolher o destaque de cada mês
alter table public.config add column if not exists winners jsonb not null default '{}'::jsonb;

-- recados editáveis do painel do barbeiro
alter table public.config add column if not exists coach jsonb not null default '{}'::jsonb;

-- valores da SEMANA (extras, assinaturas, produtos, reels)
create table if not exists public.weekly (
  barber_id uuid not null references public.barbers(id) on delete cascade,
  month text not null,
  week date not null,
  kind text not null check (kind in ('e','s','p','r')),
  val numeric not null default 0,
  primary key (barber_id, month, week, kind)
);
alter table public.weekly enable row level security;
drop policy if exists p_weekly_select on public.weekly;
create policy p_weekly_select on public.weekly for select to authenticated
  using (public.my_role() is not null);
drop policy if exists p_weekly_admin on public.weekly;
create policy p_weekly_admin on public.weekly for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- só o ADM lança e apaga lançamentos
drop policy if exists p_entries_insert on public.entries;
create policy p_entries_insert on public.entries for insert to authenticated
  with check (public.is_admin());
drop policy if exists p_entries_delete on public.entries;
create policy p_entries_delete on public.entries for delete to authenticated
  using (public.is_admin());

-- permissões das funções
grant execute on function public.is_admin()         to authenticated;
grant execute on function public.my_role()          to authenticated;
grant execute on function public.my_barber_id()     to authenticated;
grant execute on function public.is_locked(text)    to authenticated;
grant execute on function public.get_ranking(text)  to authenticated;
grant execute on function public.list_months()      to authenticated;
grant execute on function public.admin_qty(text)    to authenticated;
grant execute on function public.get_my_panel(text) to authenticated;
grant execute on function public.claim_barber(uuid) to authenticated;
