-- Weihnachtsmarkt-Kasse: automatischer Produkt-Abgleich
-- Einmal im Supabase "SQL Editor" ausführen.
--
-- Die Tabelle ist von außen nicht lesbar. Zugriff gibt es nur über die Funktion
-- kasse_sync, und die liefert nur die Produkte zum angegebenen Markt-Code.

create table if not exists public.kasse_products (
  code      text        not null,
  id        text        not null,
  updated   bigint      not null default 0,
  deleted   boolean     not null default false,
  data      jsonb,
  server_ts timestamptz not null default clock_timestamp(),
  primary key (code, id)
);
create index if not exists kasse_products_code_ts on public.kasse_products (code, server_ts);

alter table public.kasse_products enable row level security;
revoke all on public.kasse_products from anon, authenticated;

create or replace function public.kasse_sync(p_code text, p_since timestamptz, p_changes jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  c jsonb;
  is_del boolean;
begin
  if p_code is null or length(p_code) < 12 then
    raise exception 'Markt-Code zu kurz';
  end if;

  -- Änderungen übernehmen: die neueste Version eines Produkts gewinnt.
  for c in select * from jsonb_array_elements(coalesce(p_changes, '[]'::jsonb)) loop
    is_del := coalesce((c->>'deleted')::boolean, false);
    insert into kasse_products as k (code, id, updated, deleted, data, server_ts)
    values (p_code, c->>'id', (c->>'updated')::bigint, is_del,
            case when is_del then null else c->'data' end, clock_timestamp())
    on conflict (code, id) do update
      set updated = excluded.updated, deleted = excluded.deleted,
          data = excluded.data, server_ts = excluded.server_ts
      where excluded.updated > k.updated
         or (excluded.updated = k.updated and excluded.deleted and not k.deleted);
  end loop;

  -- Alles zurückgeben, was sich seit dem letzten Abgleich geändert hat
  -- (mit 2 Minuten Überlappung, doppelt ankommende Zeilen schaden nicht).
  return jsonb_build_object(
    'now', clock_timestamp(),
    'rows', coalesce((
      select jsonb_agg(jsonb_build_object('id', id, 'updated', updated, 'deleted', deleted, 'data', data))
      from kasse_products
      where code = p_code
        and (p_since is null or server_ts > p_since - interval '2 minutes')
    ), '[]'::jsonb)
  );
end
$$;

revoke all on function public.kasse_sync(text, timestamptz, jsonb) from public;
grant execute on function public.kasse_sync(text, timestamptz, jsonb) to anon, authenticated;
