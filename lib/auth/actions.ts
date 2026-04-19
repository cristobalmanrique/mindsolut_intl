"use server";
// lib/auth/actions.ts
// Server Actions de autenticación — registro, login, logout, OAuth, magic link
// Importar desde componentes cliente con: import { ... } from "@/lib/auth/actions"

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/server";

// ── Tipos ────────────────────────────────────────────────────────────────────

export type AuthResult = {
  error?: string;
  success?: string;
};

// ── Registro con email + contraseña ─────────────────────────────────────────

export async function signUpWithEmail(
  formData: FormData
): Promise<AuthResult> {
  const email = formData.get("email") as string;
  const password = formData.get("password") as string;
  const firstName = formData.get("firstName") as string;
  const lastName = formData.get("lastName") as string;
  const defaultRole = (formData.get("defaultRole") as string) || "parent";
  const locale = (formData.get("locale") as string) || "es-es";

  if (!email || !password || !firstName) {
    return { error: "Por favor completa todos los campos obligatorios." };
  }

  if (password.length < 8) {
    return { error: "La contraseña debe tener al menos 8 caracteres." };
  }

  const supabase = await createClient();

  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: {
      data: {
        first_name: firstName,
        last_name: lastName,
        default_role: defaultRole,
        roles: [defaultRole],
        auth_provider: "email",
      },
      emailRedirectTo: `${process.env.NEXT_PUBLIC_APP_URL}/${locale}/auth/callback`,
    },
  });

  if (error) {
    if (error.message.includes("already registered")) {
      return { error: "Este email ya está registrado. ¿Quieres iniciar sesión?" };
    }
    return { error: error.message };
  }

  // Si Supabase requiere confirmación de email
  if (data.user && !data.session) {
    return {
      success: "Te enviamos un email de confirmación. Revisa tu bandeja de entrada.",
    };
  }

  // Crear registro en tabla users (Supabase Auth y tabla users son independientes)
  if (data.user) {
    const admin = await createAdminClient();
    await admin.from("users").upsert({
      id: data.user.id,
      email,
      first_name: firstName,
      last_name: lastName,
      default_role: defaultRole,
      roles: [defaultRole],
      auth_provider: "email",
      subscription_tier: "free",
      password_hash: "managed_by_supabase_auth",
    });
  }

  redirect(`/${locale}/dashboard`);
}

// ── Login con email + contraseña ─────────────────────────────────────────────

export async function signInWithEmail(
  formData: FormData
): Promise<AuthResult> {
  const email = formData.get("email") as string;
  const password = formData.get("password") as string;
  const locale = (formData.get("locale") as string) || "es-es";
  const redirectTo = (formData.get("redirectTo") as string) || `/${locale}/dashboard`;

  if (!email || !password) {
    return { error: "Por favor ingresa tu email y contraseña." };
  }

  const supabase = await createClient();

  const { error } = await supabase.auth.signInWithPassword({ email, password });

  if (error) {
    if (error.message.includes("Invalid login credentials")) {
      return { error: "Email o contraseña incorrectos." };
    }
    if (error.message.includes("Email not confirmed")) {
      return { error: "Confirma tu email antes de iniciar sesión." };
    }
    return { error: error.message };
  }

  revalidatePath("/", "layout");
  redirect(redirectTo);
}

// ── Magic Link (login sin contraseña) ────────────────────────────────────────

export async function signInWithMagicLink(
  formData: FormData
): Promise<AuthResult> {
  const email = formData.get("email") as string;
  const locale = (formData.get("locale") as string) || "es-es";

  if (!email) {
    return { error: "Por favor ingresa tu email." };
  }

  const supabase = await createClient();

  const { error } = await supabase.auth.signInWithOtp({
    email,
    options: {
      emailRedirectTo: `${process.env.NEXT_PUBLIC_APP_URL}/${locale}/auth/callback`,
    },
  });

  if (error) {
    return { error: error.message };
  }

  return {
    success: "Te enviamos un enlace de acceso a tu email. Revisa tu bandeja.",
  };
}

// ── Google OAuth ──────────────────────────────────────────────────────────────

export async function signInWithGoogle(locale: string = "es-es") {
  const supabase = await createClient();

  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: "google",
    options: {
      redirectTo: `${process.env.NEXT_PUBLIC_APP_URL}/${locale}/auth/callback`,
      queryParams: {
        access_type: "offline",
        prompt: "consent",
      },
    },
  });

  if (error) {
    redirect(`/${locale}/login?error=${encodeURIComponent(error.message)}`);
  }

  if (data.url) {
    redirect(data.url);
  }
}

// ── Logout ────────────────────────────────────────────────────────────────────

export async function signOut(locale: string = "es-es") {
  const supabase = await createClient();
  await supabase.auth.signOut();
  revalidatePath("/", "layout");
  redirect(`/${locale}/login`);
}

// ── Cambiar rol activo ────────────────────────────────────────────────────────

export async function switchDefaultRole(
  role: "parent" | "teacher",
  locale: string = "es-es"
): Promise<AuthResult> {
  const supabase = await createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { error: "No autenticado." };

  const admin = await createAdminClient();
  const { error } = await admin
    .from("users")
    .update({ default_role: role })
    .eq("id", user.id);

  if (error) return { error: error.message };

  revalidatePath("/", "layout");
  return { success: "Modo de vista actualizado." };
}
