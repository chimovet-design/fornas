-- Fornas Return's: pega todo esto en Supabase > SQL Editor y pulsa "Run".
-- Ya ejecutado en el proyecto. El código del club está en la tabla ajustes.

create table if not exists public.ajustes (clave text primary key, valor text not null);
alter table public.ajustes enable row level security;  -- sin permisos: nadie la lee desde la app
insert into public.ajustes (clave, valor) values ('codigo_club', 'CAMBIA_ESTE_CODIGO')
  on conflict (clave) do update set valor = excluded.valor;

create or replace function public.es_del_club() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(current_setting('request.headers', true)::json ->> 'x-club', '')
       = (select valor from public.ajustes where clave = 'codigo_club');
$$;
grant execute on function public.es_del_club() to anon, authenticated;

create table if not exists public.eventos (
  id text primary key,
  fecha date not null,
  hora text,
  tipo text not null,
  titulo text not null,
  lugar text,
  quien text,
  notas text,
  frase text,
  fotos jsonb not null default '[]'::jsonb,
  autor text,
  creado bigint
);
alter table public.eventos enable row level security;
grant select, insert, update, delete on public.eventos to anon, authenticated;

drop policy if exists "club lee" on public.eventos;
drop policy if exists "club crea" on public.eventos;
drop policy if exists "club edita" on public.eventos;
drop policy if exists "club borra" on public.eventos;
create policy "club lee"   on public.eventos for select using (public.es_del_club());
create policy "club crea"  on public.eventos for insert with check (public.es_del_club());
create policy "club edita" on public.eventos for update using (public.es_del_club()) with check (public.es_del_club());
create policy "club borra" on public.eventos for delete using (public.es_del_club());

-- Fotos: carpeta pública de solo imágenes JPEG de hasta 5 MB
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "club sube fotos" on storage.objects;
create policy "club sube fotos" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'fotos');

-- Para cambiar el código más adelante:
-- update public.ajustes set valor = 'NUEVO_CODIGO' where clave = 'codigo_club';
