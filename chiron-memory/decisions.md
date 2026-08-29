# decision

A choice made and the reasoning behind it — the path taken over the alternatives.

## El stack elegido para el proyecto es Next.js + Supabase, reutilizando el repo `testDevSup…

What: El stack elegido para el proyecto es Next.js + Supabase, reutilizando el repo `testDevSupabase` ya conectado, con la autorización resuelta en Postgres (RLS) en vez de en la capa de aplicación. · Why: Supabase ya provee Postgres + auth + row-level security listos, y el repo existente sugería esa dirección; se confirmó explícitamente con el usuario en vez de evaluar otras combinaciones. · Where: README.md (tabla de decisiones), chiron-memory/decisions.md. <!-- id: 1b7b7024-1412-4924-8e60-750f5d181e18-0 -->
