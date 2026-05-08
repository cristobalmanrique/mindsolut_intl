// app/[locale]/primaria/[grado]/page.tsx
// Fuente de datos: seo_grade_topic_mapping (Capa SEO)
// Solo muestra temas con is_active = true en seo_grade_topic_mapping

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import {
  getGradesStatic,
  getGradeBySlug,
  getTopicsByGrade,
  getTopicsByGradeStatic,
} from "@/lib/taxonomy/queries";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";

export const dynamic = "force-dynamic";
export const revalidate = 3600;

export async function generateStaticParams() {
  const params: { locale: string; grado: string }[] = [];
  for (const locale of locales) {
    const grades = await getGradesStatic(locale);
    for (const grade of grades) {
      params.push({ locale, grado: grade.slug });
    }
  }
  return params;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; grado: string }>;
}): Promise<Metadata> {
  const { locale, grado } = await params;
  const config = localeConfig[locale as Locale];
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};

  return {
    title: `Fichas de ${grade.name} — ${config.country}`,
    description: `Fichas y ejercicios de matemáticas para ${grade.name} en ${config.country}. Descarga PDF gratis, imprime y califica con foto.`,
  };
}

// Colores por número de grado — sistema de diseño Mindsolut v1.1
const gradeColors: Record<string, string> = {
  "1": "bg-amber-100 text-amber-800 border-amber-200",
  "2": "bg-emerald-100 text-emerald-800 border-emerald-200",
  "3": "bg-blue-100 text-blue-800 border-blue-200",
  "4": "bg-violet-100 text-violet-900 border-violet-200",
  "5": "bg-pink-100 text-pink-900 border-pink-200",
  "6": "bg-red-100 text-red-800 border-red-200",
};

export default async function GradoPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string }>;
}) {
  const { locale, grado } = await params;

  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();

  const topics = await getTopicsByGrade(grade.id, locale);

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name },
  ];

  const num = grado.match(/\d+/)?.[0] || "1";
  const badgeColor = gradeColors[num] || gradeColors["1"];

  return (
    <main className="min-h-screen bg-ms-bg">
      <div className="max-w-5xl mx-auto px-4 py-8">

        <div className="mb-6">
          <Breadcrumb items={breadcrumbItems} />
        </div>

        <div className="mb-8">
          <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium border mb-3 ${badgeColor}`}>
            {num}º de Primaria
          </span>
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            {grade.name}
          </h1>
          <p className="text-base text-slate-500 mt-2">
            {topics.length} {topics.length === 1 ? "tema disponible" : "temas disponibles"} · Fichas PDF imprimibles
          </p>
        </div>

        {topics.length === 0 ? (
          <div className="bg-white border border-slate-200 rounded-xl p-8 text-center">
            <p className="text-sm text-slate-500">
              Estamos preparando fichas para este grado. Vuelve pronto.
            </p>
          </div>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            {topics.map((topic) => (
              <Link
                key={topic.id}
                href={`/${locale}/primaria/${grado}/${topic.slug}`}
                className="group flex items-center justify-between bg-white border border-slate-200 rounded-xl px-4 py-3.5 hover:shadow-sm hover:border-blue-200 transition-all"
              >
                <div>
                  <h2 className="text-sm font-medium text-slate-800 group-hover:text-blue-600 transition-colors capitalize">
                    {topic.display_name}
                  </h2>
                  <p className="text-xs text-slate-400 mt-0.5">
                    Ver fichas y ejercicios
                  </p>
                </div>
                <ChevronRight
                  size={16}
                  strokeWidth={1.5}
                  className="text-slate-300 group-hover:text-blue-600 transition-colors shrink-0 ml-3"
                />
              </Link>
            ))}
          </div>
        )}
      </div>
    </main>
  );
}
