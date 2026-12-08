-- GOLD BARBER • barbeiros veem os rankings (só o Destaque do Mês fica trancado no app)
-- Cole TUDO no SQL Editor e clique em Run.
create or replace function public.get_ranking(p_month text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  rows_ jsonb := '[]'::jsonb;
begin
  if public.my_role() is null then raise exception 'sem acesso'; end if;
  select coalesce(jsonb_agg(x), '[]'::jsonb) into rows_ from (
    select jsonb_build_object(
      'id', b.id, 'name', b.name, 'uid', b.user_id,
      'eq', greatest(0, coalesce(sum(e.qty) filter (where e.kind = 'e'), 0)),
      'ep', greatest(0, coalesce(sum(e.amount) filter (where e.kind = 'e'), 0)),
      'sq', greatest(0, coalesce(sum(e.qty) filter (where e.kind = 's'), 0)),
      'sp', greatest(0, coalesce(sum(e.amount) filter (where e.kind = 's'), 0)),
      'pq', greatest(0, coalesce(sum(e.amount) filter (where e.kind = 'p'), 0)),
      'rq', greatest(0, coalesce(sum(e.qty) filter (where e.kind = 'r'), 0)),
      'pod', coalesce(v.pod, 0), 'ret', coalesce(v.ret, 0)
    ) as x
    from public.barbers b
    left join public.entries e on e.barber_id = b.id and e.month = p_month
    left join public.evals v on v.barber_id = b.id and v.month = p_month
    group by b.id, b.name, b.user_id, v.pod, v.ret
  ) t;
  return jsonb_build_object('locked', public.is_locked(p_month), 'rows', rows_);
end $$;
grant execute on function public.get_ranking(text) to authenticated;
