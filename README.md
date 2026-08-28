# testdevsupabase

Web app multiusuario para trackear hábitos y emociones semana a semana: cada
usuario define sus propios hábitos (✓/✗) y emociones (emoji + intensidad 1–5) y
hace un check-in diario.

Este repo está en la **base del proyecto**: scaffold, cliente de Supabase y el
esquema inicial con aislamiento por usuario. Auth, check-in y vista semanal
vienen en los work orders siguientes.

## Stack

| Capa | Elección | Por qué |
| --- | --- | --- |
| Framework | **Next.js 16** (App Router, TypeScript) | Server Components para leer datos con la sesión del usuario sin exponer una API propia |
| Estilos | **Tailwind CSS v4** | Viene con el scaffold; sin capa de diseño propia todavía |
| Backend | **Supabase** (Postgres + Auth + RLS) | Auth de email/password y aislamiento por usuario resueltos en la base, sin backend propio |
| Sesión | **@supabase/ssr** | Sesión en cookies, legible tanto desde el server como desde el browser |
| Deploy | Vercel (pendiente) | — |

La decisión de fondo: **la autorización vive en Postgres, no en la app**. El
browser usa la `anon key` y es Row Level Security quien decide qué filas ve cada
usuario, así que ninguna pantalla ni endpoint puede saltearse el aislamiento por
descuido.

## Estructura

```
src/app/                              # rutas (App Router)
src/lib/supabase/client.ts            # cliente para Client Components
src/lib/supabase/server.ts            # cliente para Server Components / Actions
supabase/migrations/                  # esquema versionado
  20260828000000_init_profiles.sql    # profiles + RLS + trigger de alta
```

## Puesta en marcha

Requiere Node 20+, Docker (para el Supabase local) y la
[CLI de Supabase](https://supabase.com/docs/guides/local-development).

```bash
npm install            # refresca package-lock.json con las deps de Supabase
supabase init          # crea supabase/config.toml (aún no está en el repo)
supabase start         # levanta Postgres + Auth + Studio en local
supabase db reset      # aplica las migraciones de supabase/migrations/

cp .env.example .env.local
# pegar la API URL y la anon key que imprime `supabase start`

npm run dev            # http://localhost:3000
```

Contra un proyecto hosteado, las mismas variables salen de *Project Settings →
API*, y las migraciones se aplican con `supabase link` + `supabase db push`.

## Base de datos

`auth.users` la administra Supabase Auth. La tabla de la app es
`public.profiles`, 1:1 con `auth.users`:

- **RLS activo** con policies de `select` y `update` restringidas a
  `auth.uid() = id`.
- **Sin policy de `insert`/`delete`**: la fila la crea el trigger
  `on_auth_user_created` en el alta y la borra el `on delete cascade`.
- Es el molde de las tablas que siguen (hábitos, emociones, check-ins): columna
  `user_id` + RLS contra `auth.uid()`.

## Pendiente en esta base

- [ ] Pantallas de signup / login / logout y `middleware.ts` de refresh de sesión
- [ ] Home autenticada
- [ ] Proyecto Supabase hosteado + deploy a una URL pública
