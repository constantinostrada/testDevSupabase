# decision

A choice made and the reasoning behind it — the path taken over the alternatives.

## Stack: Next.js + Supabase, con la autorización en Postgres

**What** · El backend es Supabase (Postgres + Auth + RLS) y el front Next.js 16
con App Router y `@supabase/ssr`. El browser usa la `anon key`; quién ve qué lo
decide Row Level Security, no la aplicación.

**Why** · El MVP es público y multiusuario desde el día uno, así que el
aislamiento por usuario tenía que ser imposible de saltear por descuido. Puesto
en las policies de Postgres, aplica igual desde una pantalla, una Server Action
o una llamada directa a la API — no hay que acordarse de filtrar por `user_id`
en cada query. Descartado un backend propio: duplicaría auth y autorización sin
agregar nada al MVP.

**Where** · `src/lib/supabase/{client,server}.ts`, `supabase/migrations/`.

**Learned** · 2026-08-28, al iniciar el proyecto (work order de base).
