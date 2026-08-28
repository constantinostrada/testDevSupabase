-- Base del proyecto: tabla de perfiles ligada a auth.users + aislamiento por usuario.
--
-- auth.users la administra Supabase Auth (signup / login / logout). `profiles`
-- es la tabla de la app: 1:1 con auth.users, y es el patrón que van a seguir
-- las tablas siguientes (hábitos, emociones, check-ins), todas con user_id +
-- RLS contra auth.uid().

create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text        not null,
  created_at  timestamptz not null default now()
);

-- Sin RLS, la anon key permitiría leer toda la tabla desde el browser.
alter table public.profiles enable row level security;

-- Cada usuario ve y edita únicamente su propia fila. No hay policy de INSERT
-- ni de DELETE: las filas las crea el trigger de abajo y las borra el cascade.
create policy "profiles_select_own"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- El perfil se crea del lado de la base, no del cliente: así no puede quedar un
-- usuario en auth.users sin perfil si el signup falla a mitad de camino.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
