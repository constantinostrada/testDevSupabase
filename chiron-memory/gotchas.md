# gotcha

A non-obvious pitfall or trap, learned the hard way.

## El trigger `on_auth_user_created` que crea el perfil al registrarse debe ser `security de…

What: El trigger `on_auth_user_created` que crea el perfil al registrarse debe ser `security definer` para poder insertar en `public.profiles` pese a las policies de RLS del usuario recién creado. · Why: Sin `security definer`, el propio RLS bloquearía el insert hecho en contexto del nuevo usuario. · Where: supabase/migrations/20260828000000_init_profiles.sql, chiron-memory (gotcha registrado). <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-3 -->

## `@supabase/supabase-js` y `@supabase/ssr` quedaron declaradas en package.json vía `npm pk…

What: `@supabase/supabase-js` y `@supabase/ssr` quedaron declaradas en package.json vía `npm pkg set` pero sin correr `npm install`, por lo que el `package-lock.json` sigue siendo el del scaffold original y un `npm ci` fallaría hasta el primer `npm install`. · Why: El usuario pidió explícitamente no instalar nada más en esta entrega. · Where: package.json, README.md (nota de puesta en marcha). <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-4 -->

## No se corrió `supabase init`, por lo que falta el archivo `supabase/config.toml`; solo ex…

What: No se corrió `supabase init`, por lo que falta el archivo `supabase/config.toml`; solo existe `supabase/migrations/` con el SQL inicial, así que el proyecto Supabase local todavía no está inicializado como CLI project. · Why: El usuario cortó la sesión antes de permitir instalaciones/setup adicional, dejando esto pendiente para retomar. · Where: supabase/migrations/20260828000000_init_profiles.sql, README.md (checklist de pendientes). <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-7 -->
