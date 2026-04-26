// app/[locale]/auth/callback/route.ts
// Maneja el callback de Google OAuth y Magic Link
// Supabase redirige aquí después de autenticar

import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/server";
// import type { Locale } from "@/lib/i18n/config";

export async function GET(
  request: Request,
  { params }: { params: Promise<{ locale: string}> }
) {
  const { locale } = await params;
  const { searchParams, origin } = new URL(request.url);

  const code = searchParams.get("code");
  const error = searchParams.get("error");
  const redirectTo = searchParams.get("redirectTo") || `/${locale}/dashboard`;

  // Si hubo error en OAuth
  if (error) {
    return NextResponse.redirect(
      `${origin}/${locale}/login?error=${encodeURIComponent(error)}`
    );
  }

  if (code) {
    const supabase = await createClient();
    const { data, error: exchangeError } = await supabase.auth.exchangeCodeForSession(code);

    if (exchangeError) {
      return NextResponse.redirect(
        `${origin}/${locale}/login?error=${encodeURIComponent(exchangeError.message)}`
      );
    }

    // Sincronizar usuario en tabla users si es nuevo (Google OAuth / Magic Link)
    if (data.user) {
      const admin = await createAdminClient();

      const { data: existingUser } = await admin
        .from("users")
        .select("id")
        .eq("id", data.user.id)
        .single();

      if (!existingUser) {
        // Usuario nuevo — crearlo en la tabla users
        const provider = data.user.app_metadata?.provider || "email";
        const firstName =
          data.user.user_metadata?.full_name?.split(" ")[0] ||
          data.user.user_metadata?.name?.split(" ")[0] ||
          "";
        const lastName =
          data.user.user_metadata?.full_name?.split(" ").slice(1).join(" ") ||
          "";
        const avatarUrl =
          data.user.user_metadata?.avatar_url ||
          data.user.user_metadata?.picture ||
          null;

        await admin.from("users").insert({
          id: data.user.id,
          email: data.user.email!,
          first_name: firstName,
          last_name: lastName,
          avatar_url: avatarUrl,
          default_role: "parent",
          roles: ["parent"],
          auth_provider: provider === "google" ? "google" : "magic_link",
          subscription_tier: "free",
          password_hash: "managed_by_supabase_auth",
        });

        // Redirigir a onboarding para elegir rol
        return NextResponse.redirect(`${origin}/${locale}/onboarding`);
      }
    }

    return NextResponse.redirect(`${origin}${redirectTo}`);
  }

  return NextResponse.redirect(`${origin}/${locale}/login`);
}
