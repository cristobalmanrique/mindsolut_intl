// app/[locale]/primaria/page.tsx
// Página índice: /[locale]/primaria/
// Lista todos los grados disponibles con acceso a sus temas

import type { Metadata } from "next";
import Link from "next/link";
import { BookOpen, ChevronRight } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import { getGradesStatic} from "@/lib/taxonomy/queries";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";

export async function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];

  return {
    title: `Fichas de primaria — ${config.country}`,
    description: `Recursos educativos para todos los grados de primaria en ${config.country}. Fichas PDF descargables con corrección automática.`,
  };
}

// Colores por grado — sistema de diseño Mindsolut v1.1 (badges de grado sección 4.3)
const gradeColors: Record<string, string> = {
  "1": "bg-amber-100 text-amber-800 border-amber-200",
  "2": "bg-emerald-100 text-emerald-800 border-emerald-200",
  "3": "bg-blue-100 text-blue-800 border-blue-200",
  "4": "bg-violet-100 text-violet-900 border-violet-200",
  "5": "bg-pink-100 text-pink-900 border-pink-200",
  "6": "bg-red-100 text-red-800 border-red-200",
};

export default async function PrimariaPage({
  params,
}: {
  params: Promise<{ locale: string }>;
}) {
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const grades = await getGradesStatic(locale);

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria" },
  ];

  return (
    <main className="min-h-screen bg-ms-bg">
      <div className="max-w-5xl mx-auto px-4 py-8">

        {/* Breadcrumb */}
        <div className="mb-6">
          <Breadcrumb items={breadcrumbItems} />
        </div>

        {/* Encabezado */}
        <div className="mb-8">
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            Educación Primaria
          </h1>
          <p className="text-base text-slate-500 mt-2">
            Selecciona el grado para ver los temas y fichas disponibles.
          </p>
        </div>

        {/* Grid de grados */}
        <div className="grid grid-cols-2 sm:grid-cols-3 gap-4">
          {grades.map((grade) => {
            const num = grade.slug.match(/\d+/)?.[0] || "1";
            const colorClass = gradeColors[num] || gradeColors["1"];

            return (
              <Link
                key={grade.id}
                href={`/${locale}/primaria/${grade.slug}`}
                className="group bg-white border border-slate-200 rounded-xl p-5 hover:shadow-sm hover:border-slate-300 transition-all"
              >
                <div className="flex items-start justify-between mb-3">
                  <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium border ${colorClass}`}>
                    {num}º
                  </span>
                  <ChevronRight
                    size={16}
                    strokeWidth={1.5}
                    className="text-slate-300 group-hover:text-blue-600 transition-colors"
                  />
                </div>
                <div className="flex items-center gap-2 mb-1">
                  <BookOpen size={16} strokeWidth={1.5} className="text-slate-400" />
                  <h2 className="text-sm font-medium text-slate-800">
                    {grade.name}
                  </h2>
                </div>
                <p className="text-xs text-slate-500">
                  Ver fichas y ejercicios
                </p>
              </Link>
            );
          })}
        </div>
      </div>
    </main>
  );
}
