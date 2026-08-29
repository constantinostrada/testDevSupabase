# gotcha

A non-obvious pitfall or trap, learned the hard way.

## El trigger `on_auth_user_created` que crea el perfil al registrarse debe ser `security de…

What: El trigger `on_auth_user_created` que crea el perfil al registrarse debe ser `security definer` para poder insertar en `public.profiles` pese a las policies de RLS del usuario recién creado. · Why: Sin `security definer`, el propio RLS bloquearía el insert hecho en contexto del nuevo usuario. · Where: supabase/migrations/20260828000000_init_profiles.sql, chiron-memory (gotcha registrado). <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-3 -->

## `@supabase/supabase-js` y `@supabase/ssr` quedaron declaradas en package.json vía `npm pk…

RESUELTO (2026-08-29). What: `@supabase/supabase-js` y `@supabase/ssr` estuvieron declaradas en package.json sin `package-lock.json` actualizado, así que `npm ci` fallaba. Ya se corrió `npm install` y el lock está sincronizado. · Why: Se levantó el proyecto desde cero para verificar el README, y un lock desactualizado rompía el primer paso. · Where: package.json, package-lock.json. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-4 -->

## No se corrió `supabase init`, por lo que falta el archivo `supabase/config.toml`; solo ex…

RESUELTO (2026-08-29). What: Faltaba `supabase/config.toml` (nunca se había corrido `supabase init`). Ya está commiteado, con `project_id = "testdevsupabase"`, así que un clone limpio corre `supabase start` sin `supabase init` previo. · Why: El README promete clone-to-run en 3 minutos y `supabase init` era un paso extra que además dejaba archivos sin trackear. · Where: supabase/config.toml, supabase/.gitignore, README.md (Migraciones). <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-7 -->

## `supabase db reset` sale con error de storage aunque la migración se haya aplicado

What: `supabase db reset` aplica las migraciones y después falla con `failed to execute http request: Get "http://127.0.0.1:54321/storage/v1/bucket": context deadline exceeded`; la base queda correcta y sólo falla el health check final. · Why: `db reset` reinicia los contenedores, storage vuelve con otra IP en la red de Docker y Kong sigue ruteando a la vieja (`connect() failed (113: Host is unreachable) ... upstream: http://172.22.0.10:5000/bucket`). Se arregla con `docker restart supabase_kong_testdevsupabase` o `supabase stop && supabase start`. · Where: README.md (Problemas comunes #3). · Learned: reproducido dos veces el 2026-08-29 y confirmado el fix reiniciando Kong.

## La CLI de Supabase 2.x ya no imprime "anon key" ni "service_role key"

What: `supabase start` / `supabase status` muestran una tabla *Authentication Keys* con `Publishable` (`sb_publishable_…`) y `Secret` (`sb_secret_…`), no la anon key clásica que pide `NEXT_PUBLIC_SUPABASE_ANON_KEY`. `supabase status -o env` sí lista `ANON_KEY`, `PUBLISHABLE_KEY`, `SERVICE_ROLE_KEY` y `API_URL` con nombres de variable. · Why: Es la fuente confiable para completar `.env.local` y evita que alguien busque una clave que no aparece. La API acepta tanto `PUBLISHABLE_KEY` como `ANON_KEY` para el rol público (verificado con curl contra `/rest/v1/`). · Where: README.md (Variables de entorno, Problemas comunes #4), .env.example. · Learned: verificado con Supabase CLI 2.90.0 el 2026-08-29.

## La app arranca sin `.env.local`: el error de variables aparece recién al usar el cliente

What: `npm run dev` sin `.env.local` levanta bien y `/` responde 200, porque ninguna pantalla importa todavía `src/lib/supabase/*`. El error real (`Error: Your project's URL and Key are required to create a Supabase client!`, HTTP 500) aparece en la primera ruta que llama a `createClient()`. · Why: `client.ts` y `server.ts` leen las env vars con `!`, así que TypeScript no avisa y el fallo es en runtime, no al arrancar. · Where: src/lib/supabase/server.ts, src/lib/supabase/client.ts, README.md (Problemas comunes #1). · Learned: reproducido el 2026-08-29 con una página temporal que llamaba a `createClient()`.

## Con la anon key y sin sesión, las queries a `profiles` devuelven `[]` y `error: null`

What: RLS no devuelve 403: filtra filas. Una query con la anon key sin usuario logueado da HTTP 200 con `[]` y `error: null`, aunque la fila exista (verificado: con `SERVICE_ROLE_KEY` la misma query devuelve la fila). · Why: Las policies de `profiles` exigen `auth.uid() = id` y sin sesión no hay `auth.uid()`. Es el síntoma que más confunde al depurar "la query no trae nada". · Where: supabase/migrations/20260828000000_init_profiles.sql, README.md (Problemas comunes #2). · Learned: verificado el 2026-08-29 dando de alta un usuario por `/auth/v1/signup` y comparando las tres variantes (anon sin sesión, anon con access_token, service_role).
