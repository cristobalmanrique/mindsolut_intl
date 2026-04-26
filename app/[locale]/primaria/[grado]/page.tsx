// app/[locale]/primaria/[grado]/page.tsx
// Página de grado: /[locale]/primaria/[grado]/
// Lista todos los temas del grado con su sentido matemático
export const dynamic = "force-dynamic";
export const revalidate = 3600; // revalidar cada hora

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
// import { getGrades, getGradeBySlug, getTopicsByGrade } from "@/lib/taxonomy/queries";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";
import { getGradesStatic, getGradeBySlug, getTopicsByGradeStatic } from "@/lib/taxonomy/queries";


export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; grado: string }>;
}): Promise<Metadata> {
  const { grado } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};

  const config = localeConfig[locale];
  const num = grado.match(/\d+/)?.[0];

  return {
    title: `Fichas de ${grade.name} — ${config.country}`,
    description: `Fichas y ejercicios de matemáticas para ${grade.name} en ${config.country}. Descarga PDF gratis, corrección automática por foto.`,
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => [
          localeConfig[l].language === "pt" ? "pt-BR" : `${localeConfig[l].language}-${localeConfig[l].countryCode}`,
          `/${l}/primaria/${l === "pt-br" ? `${num}-ano` : grado}`,
        ])
      ),
    },
  };
}

// Colores por sentido — sistema de diseño Mindsolut v1.1 sección 1.2
const senseColors: Record<number, { text: string; bg: string }> = {
  1: { text: "text-blue-800",    bg: "bg-blue-100" },
  2: { text: "text-emerald-800", bg: "bg-emerald-100" },
  3: { text: "text-violet-900",  bg: "bg-violet-100" },
  4: { text: "text-amber-800",   bg: "bg-amber-100" },
  5: { text: "text-pink-900",    bg: "bg-pink-100" },
  6: { text: "text-red-800",     bg: "bg-red-100" },
};

export default async function GradoPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string }>;
}) {
  const { grado } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;

  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();

  const topics = await getTopicsByGradeStatic(grade.id, locale);

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name },
  ];

  // Agrupar temas por sentido
  const topicsBySense = topics.reduce((acc, topic) => {
    const key = topic.sense_sort_order;
    if (!acc[key]) acc[key] = { name: topic.sense_name, sort_order: key, topics: [] };
    acc[key].topics.push(topic);
    return acc;
  }, {} as Record<number, { name: string; sort_order: number; topics: typeof topics }>);

  const senseGroups = Object.values(topicsBySense).sort((a, b) => a.sort_order - b.sort_order);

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
            {grade.name}
          </h1>
          <p className="text-base text-slate-500 mt-2">
            {topics.length} temas disponibles · Fichas PDF imprimibles
          </p>
        </div>

        {/* Temas agrupados por sentido */}
        <div className="space-y-8">
          {senseGroups.map((group) => {
            const colors = senseColors[group.sort_order] || senseColors[1];
            return (
              <section key={group.sort_order}>
                {/* Label de sentido — no aparece en URL, solo en UI */}
                <div className="flex items-center gap-2 mb-3">
                  <span className={`text-xs font-medium uppercase tracking-wide px-2.5 py-1 rounded-full ${colors.bg} ${colors.text}`}>
                    {group.name}
                  </span>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  {group.topics.map((topic) => (
                    <Link
                      key={topic.id}
                      href={`/${locale}/primaria/${grado}/${topic.slug}`}
                      className="group flex items-center justify-between bg-white border border-slate-200 rounded-xl px-4 py-3.5 hover:shadow-sm hover:border-slate-300 transition-all"
                    >
                      <div>
                        <h2 className="text-sm font-medium text-slate-800 group-hover:text-blue-600 transition-colors">
                          {topic.name}
                        </h2>
                        {topic.description && (
                          <p className="text-xs text-slate-500 mt-0.5 line-clamp-1">
                            {topic.description}
                          </p>
                        )}
                      </div>
                      <ChevronRight
                        size={16}
                        strokeWidth={1.5}
                        className="text-slate-300 group-hover:text-blue-600 transition-colors shrink-0 ml-3"
                      />
                    </Link>
                  ))}
                </div>
              </section>
            );
          })}
        </div>
      </div>
    </main>
  );
}
