# testdevsupabase

Web app multiusuario para trackear hábitos y emociones semana a semana: cada
usuario define sus propios hábitos (✓/✗) y emociones (emoji + intensidad 1–5) y
hace un check-in diario.

Este repo está en la **base del proyecto**: scaffold de Next.js, cliente de
Supabase y el esquema inicial con aislamiento por usuario. Auth, check-in y
vista semanal vienen en los work orders siguientes.

---

## Arrancar en 3 minutos

Con los [prerequisitos](#prerequisitos) instalados y **Docker corriendo**:

```bash
git clone https://github.com/constantinostrada/testDevSupabase.git
cd testDevSupabase

npm install

supabase start                 # levanta Postgres+Auth+Studio y aplica las migraciones
                               # la primera vez baja ~10 imágenes de Docker (varios minutos)

cp .env.example .env.local     # y completalo con los valores del paso siguiente
supabase status -o env         # imprime API_URL y PUBLISHABLE_KEY para pegar en .env.local

npm run dev                    # http://localhost:3000
```

El orden importa: los valores del `.env.local` salen de lo que imprime
`supabase start` / `supabase status`, así que el stack local va **antes** de
completar el archivo. `next dev` relee `.env.local` en caliente (loguea
`Reload env: .env.local`), así que no hace falta reiniciar el server si lo
completás con el server ya arriba.

---

## Prerequisitos

| Herramienta | Mínimo | Verificado con | Para qué |
| --- | --- | --- | --- |
| **Node.js** | 20.9 (requisito de Next 16) | `v24.11.1` | Correr y compilar la app |
| **npm** | el que trae Node 20+ | `11.6.2` | El repo versiona `package-lock.json`: es npm, no pnpm/yarn |
| **Supabase CLI** | 2.x | `2.90.0` | Stack local y migraciones |
| **Docker** | cualquiera con Compose v2 | `29.1.3` | `supabase start` levanta todo en contenedores |

```bash
node -v && npm -v && supabase --version && docker --version
docker info > /dev/null && echo "Docker corriendo"   # supabase start falla si el daemon está parado
```

Instalar la CLI de Supabase: `brew install supabase/tap/supabase` (macOS) o las
[otras opciones](https://supabase.com/docs/guides/local-development/cli/getting-started).

---

## Variables de entorno

La plantilla versionada es **[`.env.example`](.env.example)**. Copiala a
`.env.local` (`.gitignore` ignora `.env*` salvo `.env.example`, así que
`.env.local` nunca se commitea).

| Variable | Qué es | ¿Pública? | De dónde sale |
| --- | --- | --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | URL de la API del proyecto Supabase | **Pública** — `NEXT_PUBLIC_` se inlinea en el bundle del browser | **Local:** `supabase status -o env` → `API_URL` (`http://127.0.0.1:54321`).<br>**Hosteado:** Dashboard → *Project Settings → API* → *Project URL* |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Clave anónima/publishable con la que el browser habla con Supabase | **Pública** — se expone a propósito; quien autoriza es RLS en Postgres | **Local:** `supabase status -o env` → `PUBLISHABLE_KEY` (`sb_publishable_…`) o `ANON_KEY` (el JWT legacy); ambos funcionan.<br>**Hosteado:** Dashboard → *Project Settings → API Keys* → *publishable* / *anon public* |

Son las dos únicas variables que lee el código, en
[`src/lib/supabase/client.ts`](src/lib/supabase/client.ts) y
[`src/lib/supabase/server.ts`](src/lib/supabase/server.ts).

> **Nunca** pongas la *secret* / *service_role* key en una variable
> `NEXT_PUBLIC_`: esa clave saltea RLS y `NEXT_PUBLIC_` la publica en el
> JavaScript que descarga cualquier visitante. La secret key sólo va en un
> entorno de servidor, sin el prefijo, y hoy este proyecto no la usa.

---

## Correr en local

Scripts tal cual están en [`package.json`](package.json):

| Comando | Qué corre | Resultado |
| --- | --- | --- |
| `npm run dev` | `next dev` (Turbopack) | http://localhost:3000 |
| `npm run build` | `next build` | Build de producción en `.next/` |
| `npm start` | `next start` | Sirve el build de producción en el puerto 3000 |
| `npm run lint` | `eslint` | Lint con `eslint-config-next` |

Si el 3000 está ocupado, Next **no falla**: elige otro puerto y lo avisa, así
que el puerto real es el que imprime al arrancar.

```
⚠ Port 3000 is in use by process 50067, using available port 3003 instead.
▲ Next.js 16.3.3 (Turbopack)
- Local:         http://localhost:3003
```

Servicios del stack local (`supabase status`):

| Servicio | URL |
| --- | --- |
| API (REST/Auth) | http://127.0.0.1:54321 |
| Studio (explorar la base) | http://127.0.0.1:54323 |
| Mailpit (mails de signup) | http://127.0.0.1:54324 |
| Postgres | `postgresql://postgres:postgres@127.0.0.1:54322/postgres` |

Para apagar todo: `supabase stop` (con `--backup` si querés conservar los datos).

---

## Migraciones

El esquema vive versionado en [`supabase/migrations/`](supabase/migrations) y lo
maneja la **CLI de Supabase** (no hay script propio). `supabase/config.toml`
está commiteado, así que **no hace falta correr `supabase init`**.

### Contra la instancia local

```bash
supabase start                 # en el primer arranque aplica las migraciones pendientes
supabase db reset              # recrea la base desde cero y reaplica TODAS las migraciones
supabase migration list --local  # qué migraciones están aplicadas
supabase db diff               # ¿la base local se fue de lo que dicen las migraciones?
```

`supabase db reset` es el comando del día a día: es la única forma de aplicar un
cambio a una migración ya aplicada (borra los datos locales, incluidos los
usuarios de prueba). Salida esperada:

```
Applying migration 20260828000000_init_profiles.sql...
Finished supabase db reset on branch main.
```

### Escribir una migración nueva

```bash
supabase migration new nombre_del_cambio   # crea supabase/migrations/<timestamp>_nombre_del_cambio.sql
# escribís el SQL a mano y lo aplicás con:
supabase db reset
```

### Contra un proyecto hosteado

```bash
supabase link --project-ref <ref>   # <ref> = el ID en la URL del dashboard
supabase db push                    # aplica a la nube las migraciones que falten
supabase migration list             # compara Local vs Remote (necesita estar linkeado)
```

> ⚠️ **Sin verificar**: todavía no existe un proyecto Supabase hosteado para
> este repo (ver [Pendiente](#pendiente-en-esta-base)), así que este flujo está
> documentado desde la CLI pero no probado punta a punta. Todo lo demás en este
> README sí se corrió sobre un clone limpio.

---

## Estructura de `src/`

Dos subcarpetas de primer nivel, nada más:

| Carpeta | Qué vive ahí |
| --- | --- |
| [`src/app/`](src/app) | Rutas del App Router: `layout.tsx` (shell + fuentes), `page.tsx` (home, todavía la del scaffold), `globals.css` (Tailwind v4) y el `favicon.ico` |
| [`src/lib/`](src/lib) | Código que no es una ruta; hoy sólo `lib/supabase/` con `client.ts` (Client Components) y `server.ts` (Server Components / Actions, sesión por cookies) |

Fuera de `src/`: `supabase/migrations/` (esquema versionado), `supabase/config.toml`
(puertos y configuración del stack local) y `public/` (assets estáticos).

---

## Problemas comunes

### 1. Faltan las variables de entorno

**Síntoma.** La pantalla que usa Supabase tira 500 y el server loguea:

```
⨯ Error: Your project's URL and Key are required to create a Supabase client!

Check your Supabase project's API settings to find these values

https://supabase.com/dashboard/project/_/settings/api
    at createClient (src/lib/supabase/server.ts:10:28)
```

Desde un Client Component el mensaje es casi igual pero con prefijo:
`@supabase/ssr: Your project's URL and API key are required to create a Supabase client!`

**Ojo con el falso positivo:** hoy la home no usa el cliente de Supabase, así que
`npm run dev` **arranca bien sin `.env.local`** y http://localhost:3000 responde
200. El error recién aparece en la primera pantalla que llama a `createClient()`.

**Causa.** `client.ts` y `server.ts` leen `process.env.NEXT_PUBLIC_SUPABASE_URL`
y `NEXT_PUBLIC_SUPABASE_ANON_KEY` con `!` (TypeScript se calla, pero en runtime
llegan `undefined` y `@supabase/ssr` tira). Pasa si no creaste `.env.local`, si
lo llamaste `.env.production`, o si le erraste al nombre de la variable.

**Solución.**
1. `cp .env.example .env.local` en la raíz del repo (no dentro de `src/`).
2. `supabase status -o env` y pegar `API_URL` → `NEXT_PUBLIC_SUPABASE_URL` y
   `PUBLISHABLE_KEY` → `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
3. Confirmá que el server loguea `Reload env: .env.local`. Si no aparece,
   reiniciá `npm run dev`.

### 2. Una query devuelve `[]` sin error (RLS)

**Síntoma.** Una tabla que sabés que tiene filas devuelve
`{ data: [], error: null }` y HTTP 200. No hay error, no hay 403: simplemente no
viene nada. Verificado en este repo con un usuario dado de alta:

```bash
# con la anon key y sin sesión → 200 y []
curl "$REST_URL/profiles?select=*" -H "apikey: $ANON_KEY" -H "Authorization: Bearer $ANON_KEY"
[]

# con la service_role key (saltea RLS) → la fila está
curl "$REST_URL/profiles?select=*" -H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY"
[{"id":"8d1cb03c-…","email":"demo@example.com","created_at":"…"}]
```

**Causa.** `profiles` tiene RLS activo y sus policies exigen
`auth.uid() = id`. Con la anon key y **sin sesión** no hay `auth.uid()`, así que
Postgres filtra todas las filas — y filtrar no es un error, por eso viene
`error: null`. Es el comportamiento buscado, no un bug.

**Solución.**
1. Verificá que las filas existan de verdad: Studio (http://127.0.0.1:54323) o
   la misma query con la `SERVICE_ROLE_KEY` **desde la terminal**, nunca desde
   el browser.
2. Si existen, el problema es la sesión: la query tiene que correr con un
   usuario logueado (`supabase.auth.getUser()` debe devolver uno).
3. Si el usuario está logueado y aun así no ve nada, falta la policy: revisá
   `supabase/migrations/` — hoy `profiles` sólo tiene policies de `select` y
   `update`; un `insert` desde el cliente se rechaza por diseño.

**No arregles esto pasando la service_role key al cliente del browser.** Esa
clave saltea RLS: cualquiera podría leer y escribir las filas de todos. El
cliente del browser va siempre con la anon/publishable key.

### 3. `supabase db reset` termina con error de storage

**Síntoma.** La migración se aplica pero el comando sale con código de error:

```
Applying migration 20260828000000_init_profiles.sql...
Restarting containers...
failed to execute http request: Get "http://127.0.0.1:54321/storage/v1/bucket": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
```

**Causa.** `db reset` reinicia los contenedores y storage vuelve con otra IP en
la red de Docker, pero Kong (el gateway del 54321) sigue apuntando a la vieja.
En los logs de Kong (`docker logs supabase_kong_testdevsupabase`):

```
connect() failed (113: Host is unreachable) while connecting to upstream, ... upstream: "http://172.22.0.10:5000/bucket"
```

La base **queda bien**: es sólo el health check final de storage el que falla.

**Solución.**
1. Confirmá que la migración se aplicó: `supabase migration list --local`.
2. Reiniciá el gateway: `docker restart supabase_kong_testdevsupabase`
   (o, más prolijo, `supabase stop && supabase start`).
3. Volvé a correr `supabase db reset`: ahora cierra con
   `Finished supabase db reset on branch main.`

### 4. "No encuentro la anon key en la salida de `supabase start`"

**Síntoma.** `supabase start` / `supabase status` imprimen una tabla
*Authentication Keys* con **Publishable** (`sb_publishable_…`) y **Secret**
(`sb_secret_…`), pero ninguna línea que diga *anon key* ni *service_role key*,
que es lo que pide `.env.example` y lo que nombra la documentación vieja.

**Causa.** La CLI 2.x muestra el formato nuevo de claves. La `anon key` de toda
la vida (un JWT largo) sigue existiendo, sólo que no se imprime en esa tabla.

**Solución.** `supabase status -o env` lista todo con nombres de variable
(`ANON_KEY`, `PUBLISHABLE_KEY`, `SERVICE_ROLE_KEY`, `API_URL`…). Para
`NEXT_PUBLIC_SUPABASE_ANON_KEY` sirve cualquiera de las dos públicas:
verificamos que la API acepta tanto `PUBLISHABLE_KEY` como `ANON_KEY`.

---

## Stack

| Capa | Elección | Por qué |
| --- | --- | --- |
| Framework | **Next.js 16** (App Router, TypeScript) | Server Components para leer datos con la sesión del usuario sin exponer una API propia |
| Estilos | **Tailwind CSS v4** | Viene con el scaffold; sin capa de diseño propia todavía |
| Backend | **Supabase** (Postgres + Auth + RLS) | Auth de email/password y aislamiento por usuario resueltos en la base, sin backend propio |
| Sesión | **@supabase/ssr** | Sesión en cookies, legible tanto desde el server como desde el browser |
| Deploy | Vercel (pendiente) | — |

La decisión de fondo: **la autorización vive en Postgres, no en la app**. El
browser usa la clave pública y es Row Level Security quien decide qué filas ve
cada usuario, así que ninguna pantalla ni endpoint puede saltearse el
aislamiento por descuido.

## Base de datos

`auth.users` la administra Supabase Auth. La tabla de la app es
`public.profiles`, 1:1 con `auth.users`:

- **RLS activo** con policies de `select` y `update` restringidas a
  `auth.uid() = id`.
- **Sin policy de `insert`/`delete`**: la fila la crea el trigger
  `on_auth_user_created` (`security definer`, si no el propio RLS bloquearía el
  insert) y la borra el `on delete cascade`.
- Es el molde de las tablas que siguen (hábitos, emociones, check-ins): columna
  `user_id` + RLS contra `auth.uid()`.

## Pendiente en esta base

- [ ] Pantallas de signup / login / logout y `middleware.ts` de refresh de sesión
- [ ] Home autenticada (hoy `src/app/page.tsx` sigue siendo la del scaffold)
- [ ] Proyecto Supabase hosteado + deploy a una URL pública
