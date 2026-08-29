# convention

A rule the codebase follows — naming, patterns, and where things live.

## Toda tabla nueva del proyecto debe llevar `user_id` y policies de RLS basadas en `auth.ui…

What: Toda tabla nueva del proyecto debe llevar `user_id` y policies de RLS basadas en `auth.uid()` para aislar datos por usuario. · Why: Es el mecanismo elegido para cumplir el criterio de aceptación de aislamiento de datos por usuario sin lógica de autorización adicional en la app. · Where: supabase/migrations/20260828000000_init_profiles.sql, chiron-memory/decisions.md. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-1 -->

## `.gitignore` ignora `.env*` por defecto del scaffold de Next.js, así que se agregó la lín…

What: `.gitignore` ignora `.env*` por defecto del scaffold de Next.js, así que se agregó la línea `!.env.example` para poder commitear la plantilla de variables de entorno de Supabase. · Why: — · Where: .gitignore, .env.example. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-5 -->
