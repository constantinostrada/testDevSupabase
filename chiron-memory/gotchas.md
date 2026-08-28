# gotcha

A non-obvious pitfall or trap, learned the hard way.

## El perfil lo crea un trigger en la base, no el cliente tras el signup

**What** · `public.profiles` se puebla con el trigger `on_auth_user_created`
(`security definer`, `search_path = ''`) sobre `auth.users`. Por eso la tabla no
tiene policy de `insert`: el cliente no debe crear su propia fila.

**Why** · Si el perfil se creara desde el front después del signup, un fallo de
red entre ambos pasos dejaría un usuario en `auth.users` sin perfil, y la app
rompería en el próximo login. El trigger lo hace en la misma transacción del
alta. `search_path = ''` es obligatorio en funciones `security definer`, de ahí
que las referencias vayan calificadas (`public.profiles`).

**Where** · `supabase/migrations/20260828000000_init_profiles.sql`.

**Learned** · 2026-08-28, al definir el esquema inicial.
