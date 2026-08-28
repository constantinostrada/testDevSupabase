# convention

A rule the codebase follows — naming, patterns, and where things live.

## Toda tabla de datos de usuario lleva `user_id` + RLS contra `auth.uid()`

**What** · Cada tabla nueva en `public` que guarde datos de un usuario declara
`user_id uuid references auth.users(id) on delete cascade`, hace
`enable row level security` y define policies con `(select auth.uid()) = user_id`.
`public.profiles` es el molde (ahí la columna se llama `id` porque es 1:1 con
`auth.users`).

**Why** · Es el único punto donde se aplica el aislamiento entre usuarios. Una
tabla sin RLS queda legible entera desde el browser con la `anon key`. El
`(select auth.uid())` va envuelto en subquery para que Postgres lo evalúe una
vez por query y no una vez por fila.

**Where** · `supabase/migrations/20260828000000_init_profiles.sql`.

**Learned** · 2026-08-28, al definir el esquema inicial.
