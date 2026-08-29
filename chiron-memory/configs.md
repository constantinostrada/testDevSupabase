# config

Setup and configuration — env vars, flags, how to run the project.

## `.env.example` define las variables `NEXT_PUBLIC_SUPABASE_URL` y `NEXT_PUBLIC_SUPABASE_AN…

What: `.env.example` define las variables `NEXT_PUBLIC_SUPABASE_URL` y `NEXT_PUBLIC_SUPABASE_ANON_KEY` como plantilla mínima para correr la app localmente contra Supabase. · Why: — · Where: .env.example. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-8 -->

## Puertos del stack local de Supabase y comandos de migraciones del proyecto

What: El stack local expone API en `http://127.0.0.1:54321`, Studio en `:54323`, Mailpit en `:54324` y Postgres en `:54322`; la app corre con `npm run dev` (`next dev`) en `http://localhost:3000`. Las migraciones se manejan sólo con la CLI de Supabase: `supabase start` las aplica en el primer arranque, `supabase db reset` recrea y reaplica todo, `supabase migration new <nombre>` crea una, `supabase migration list --local` muestra las aplicadas y `supabase db diff` detecta drift. Contra un proyecto hosteado sería `supabase link --project-ref <ref>` + `supabase db push`. · Why: No hay script propio de migraciones; el README documenta estos comandos como el flujo oficial. · Where: README.md (Correr en local, Migraciones), supabase/config.toml. · Learned: verificado el 2026-08-29 salvo el flujo remoto, que no se pudo probar porque todavía no existe proyecto hosteado.
