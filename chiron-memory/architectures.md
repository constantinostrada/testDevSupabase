# architecture

How the system is put together — layers, boundaries, and how data flows.

## `public.profiles` es una tabla 1:1 con `auth.users`, con RLS activo y policies de `select…

What: `public.profiles` es una tabla 1:1 con `auth.users`, con RLS activo y policies de `select`/`update` restringidas a `auth.uid()`, poblada automáticamente por un trigger `on_auth_user_created` al darse de alta un usuario. · Why: — · Where: supabase/migrations/20260828000000_init_profiles.sql. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-2 -->

## Los clientes de Supabase se dividen en `src/lib/supabase/client.ts` (para browser/Client…

What: Los clientes de Supabase se dividen en `src/lib/supabase/client.ts` (para browser/Client Components) y `src/lib/supabase/server.ts` (para Server Components/Actions), ambos vía `@supabase/ssr` para mantener la sesión en cookies en vez de localStorage. · Why: `@supabase/ssr` requiere instancias distintas según el contexto de ejecución (browser vs servidor) para propagar correctamente las cookies de sesión en Next.js App Router. · Where: src/lib/supabase/client.ts, src/lib/supabase/server.ts. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-6 -->
