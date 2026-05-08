// app/r/[codigo]/route.ts
// URLs cortas permanentes para QR en fichas impresas
// Redirigen a la página de solución del recurso
// Registro el escaneo en behavior_events automáticamente

import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";

export async function GET(
  request: Request,
  { params }: { params: Promise<{ codigo: string }> }
) {
  const { codigo } = await params;

  if (!codigo) {
    return NextResponse.redirect(new URL("/", request.url));
  }

  const supabase = await createClient();

  // Buscar el redirect por short_code
  const { data, error } = await supabase
    .from("qr_redirects")
    .select("id, target_url, is_active, resource_id")
    .eq("short_code", codigo)
    .single();

  // Código no encontrado o inactivo → home
  if (error || !data || !data.is_active) {
    return NextResponse.redirect(new URL("/", request.url));
  }

  // Registrar escaneo en behavior_events (sin bloquear el redirect)
  const ip = request.headers.get("x-forwarded-for")?.split(",")[0] ?? null;
  const userAgent = request.headers.get("user-agent") ?? null;
  const referer = request.headers.get("referer") ?? null;

  // Fire and forget — no await para no demorar el redirect
  supabase.from("behavior_events").insert({
    event_type: "qr_scan",
    entity_type: "resource",
    entity_id: data.resource_id,
    metadata: { short_code: codigo, qr_redirect_id: data.id },
    ip_country: null,
    user_agent: userAgent,
    referrer: referer,
  }).then(() => {
    // Actualizar scan_count en qr_redirects
    supabase
      .from("qr_redirects")
      .update({
        scan_count: supabase.rpc("increment_scan_count", { row_id: data.id }),
        updated_at: new Date().toISOString(),
      })
      .eq("id", data.id);
  });

  // Redirect inmediato a la URL de solución
  return NextResponse.redirect(new URL(data.target_url, request.url), {
    status: 302, // temporal — permite actualizar target_url en el futuro
  });
}
