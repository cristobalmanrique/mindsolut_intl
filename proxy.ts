// middleware.ts
// Ubicación: raíz del proyecto (mismo nivel que app/)
// Maneja: redirección de locales + protección de rutas autenticadas

import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { locales, defaultLocale, isValidLocale, detectLocale } from "@/lib/i18n/config";
import { createServerClient } from "@supabase/ssr";

// Rutas que NO requieren locale en la URL
const PUBLIC_ROUTES_NO_LOCALE = [
  "/api",
  "/_next",
  "/favicon.ico",
  "/robots.txt",
  "/sitemap.xml",
  "/r/",           // URLs cortas de QR — sin locale
];

// Rutas autenticadas — redirigen a login si no hay sesión
const PROTECTED_PATHS = [
  "/dashboard",
  "/descargas",
  "/favoritos",
  "/calificacion",
  "/suscripcion/gestionar",
];
export async function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // 1. Ignorar rutas que no necesitan procesamiento de locale
  if (PUBLIC_ROUTES_NO_LOCALE.some((route) => pathname.startsWith(route))) {
    return NextResponse.next();
  }

  // 2. Detectar si la URL ya tiene un locale válido
  const pathnameSegments = pathname.split("/").filter(Boolean);
  const firstSegment = pathnameSegments[0];
  const hasLocale = firstSegment && isValidLocale(firstSegment);

  // 3. Si no tiene locale, redirigir con el locale detectado
  if (!hasLocale) {
    const detectedLocale = detectLocale(
      request.headers.get("accept-language")
    );
    const newUrl = request.nextUrl.clone();
    newUrl.pathname = `/${detectedLocale}${pathname}`;
    return NextResponse.redirect(newUrl);
  }

  const locale = firstSegment;
  const pathWithoutLocale = "/" + pathnameSegments.slice(1).join("/");

  // 4. Verificar autenticación para rutas protegidas
  const isProtectedPath = PROTECTED_PATHS.some((path) =>
    pathWithoutLocale.startsWith(path)
  );

  if (isProtectedPath) {
    const supabaseResponse = NextResponse.next({ request });

    const supabase = createServerClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
      {
        cookies: {
          getAll() {
            return request.cookies.getAll();
          },
          setAll(cookiesToSet) {
            cookiesToSet.forEach(({ name, value, options }) => {
              supabaseResponse.cookies.set(name, value, options);
            });
          },
        },
      }
    );

    const { data: { user } } = await supabase.auth.getUser();

    if (!user) {
      const loginUrl = request.nextUrl.clone();
      loginUrl.pathname = `/${locale}/login`;
      loginUrl.searchParams.set("redirectTo", pathname);
      return NextResponse.redirect(loginUrl);
    }

    return supabaseResponse;
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    /*
     * Ejecutar middleware en todas las rutas excepto:
     * - _next/static (archivos estáticos)
     * - _next/image (optimización de imágenes)
     * - favicon.ico
     * - archivos con extensión (ej: .png, .jpg, .pdf)
     */
    "/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp|pdf|ico)$).*)",
  ],
};
