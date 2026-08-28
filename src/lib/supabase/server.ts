import { cookies } from "next/headers";
import { createServerClient } from "@supabase/ssr";

/** Cliente de Supabase para Server Components, Route Handlers y Server Actions.
 *  La sesión viaja en cookies, así que hay que crearlo por request (nunca
 *  guardarlo en una variable de módulo). */
export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          try {
            for (const { name, value, options } of cookiesToSet) {
              cookieStore.set(name, value, options);
            }
          } catch {
            // Server Component: no se pueden escribir cookies. El refresh de
            // sesión lo hace el middleware, así que se puede ignorar.
          }
        },
      },
    },
  );
}
