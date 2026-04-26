// app/[locale]/dashboard/page.tsx
// Dashboard principal — experiencia diferenciada por rol
// Es un Server Component: lee el usuario desde Supabase en el servidor

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/server";
import { DashboardClient } from "@/components/dashboard/DashboardClient";
import type { Locale } from "@/lib/i18n/config";

export default async function DashboardPage({
  params,
}: {
  params: Promise<{ locale: string }>;
}) {
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const supabase = await createClient();

  // Verificar sesión
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect(`/${locale}/login`);

  // Obtener datos del usuario desde la tabla users
  const admin = await createAdminClient();
  const { data: userData } = await admin
    .from("users")
    .select("id, first_name, last_name, default_role, roles, subscription_tier, avatar_url")
    .eq("id", user.id)
    .single();

  if (!userData) redirect(`/${locale}/onboarding`);

  // Obtener estadísticas básicas
  const { count: downloadCount } = await admin
    .from("downloads")
    .select("*", { count: "exact", head: true })
    .eq("user_id", user.id);

  const { count: gradingCount } = await admin
    .from("grading_submissions")
    .select("*", { count: "exact", head: true })
    .eq("user_id", user.id);

  const { count: favoritesCount } = await admin
    .from("user_favorites")
    .select("*", { count: "exact", head: true })
    .eq("user_id", user.id);

  return (
    <DashboardClient
      user={userData}
      locale={locale}
      stats={{
        downloads: downloadCount || 0,
        gradings: gradingCount || 0,
        favorites: favoritesCount || 0,
      }}
    />
  );
}
