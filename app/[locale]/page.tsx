// app/[locale]/page.tsx
// Página de inicio — temporal para verificar routing multi-locale
// Se reemplaza en Semana 4 con la home real

import { localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";
import type { Metadata } from "next";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];

  return {
    title: `Fichas de matemáticas para primaria — ${config.country}`,
  };
}

export default async function HomePage({
  params,
}: {
  params: Promise<{ locale: string }>;
}) {
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];

  return (
    <main className="min-h-screen flex items-center justify-center p-8">
      <div className="max-w-lg text-center space-y-4">
        <p className="text-5xl">{config.flag}</p>
        <h1 className="text-3xl font-bold text-gray-900">
          Mindsolut
        </h1>
        <p className="text-gray-500 text-lg">
          Plataforma de recursos educativos de matemáticas para primaria
        </p>
        <div className="inline-flex items-center gap-2 bg-gray-100 rounded-full px-4 py-2 text-sm text-gray-600">
          <span className="w-2 h-2 rounded-full bg-green-500 inline-block"></span>
          Locale activo: <code className="font-mono font-semibold">{locale}</code>
          &nbsp;·&nbsp;{config.country}
        </div>
        <p className="text-xs text-gray-400 mt-8">
          Infraestructura lista · Semana 1 completada
        </p>
      </div>
    </main>
  );
}
