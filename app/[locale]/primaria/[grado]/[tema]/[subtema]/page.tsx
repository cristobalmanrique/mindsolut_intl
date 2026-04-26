// app/[locale]/primaria/[grado]/[tema]/[subtema]/page.tsx
// Página de subtema: /[locale]/primaria/[grado]/[tema]/[subtema]/
export const dynamic = "force-dynamic";
export const revalidate = 3600; // revalidar cada hora

import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { BookOpen } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";
import { getGradesStatic, getGradeBySlug, getTopicsByGradeStatic, getTopicBySlug, getSubtopicsByTopicStatic, getSubtopicBySlug } from "@/lib/taxonomy/queries";


const senseColors: Record<number, { text: string; bg: string }> = {
  1: { text: "text-blue-800",    bg: "bg-blue-100" },
  2: { text: "text-emerald-800", bg: "bg-emerald-100" },
  3: { text: "text-violet-900",  bg: "bg-violet-100" },
  4: { text: "text-amber-800",   bg: "bg-amber-100" },
  5: { text: "text-pink-900",    bg: "bg-pink-100" },
  6: { text: "text-red-800",     bg: "bg-red-100" },
};


export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string; subtema: string }>;
}): Promise<Metadata> {
  const { grado, tema, subtema } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};
  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) return {};
  const subtopicData = await getSubtopicBySlug(subtema, topic.id, locale);
  if (!subtopicData) return {};

  return {
    title: `${subtopicData.name} para ${grade.name} — Fichas PDF imprimibles`,
    description: `${subtopicData.name} para ${grade.name}. Fichas de ${topic.name} con soluciones. Descarga PDF gratis, corrección automática. Alineado a ${locale === "es-es" ? "LOMLOE" : "currículo oficial"}.`,
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => {
          const num = grado.match(/\d+/)?.[0];
          const gradeSlug = l === "pt-br" ? `${num}-ano` : grado;
          return [
            localeConfig[l].language === "pt" ? "pt-BR" : `${localeConfig[l].language}-${localeConfig[l].countryCode}`,
            `/${l}/primaria/${gradeSlug}/${tema}/${subtema}`,
          ];
        })
      ),
    },
  };
}

export default async function SubtemaPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string; subtema: string }>;
}) {
  const { grado, tema, subtema } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();
  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) notFound();
  const subtopicData = await getSubtopicBySlug(subtema, topic.id, locale);
  if (!subtopicData) notFound();

  const colors = senseColors[topic.sense_sort_order] || senseColors[1];

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name, href: `/${locale}/primaria/${grado}` },
    { label: topic.name, href: `/${locale}/primaria/${grado}/${tema}` },
    { label: subtopicData.name },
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
          <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium mb-3 ${colors.bg} ${colors.text}`}>
            {topic.sense_name}
          </span>
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            {subtopicData.name}
          </h1>
          <p className="text-base text-slate-500 mt-1">
            {topic.name} · {grade.name}
          </p>
          {subtopicData.description && (
            <p className="text-base text-slate-500 mt-2 leading-relaxed">
              {subtopicData.description}
            </p>
          )}
        </div>

        {/* Fichas del subtema — placeholder hasta Semana 6 */}
        <section className="mb-10">
          <h2 className="text-lg font-medium text-slate-800 mb-4">
            Fichas de {subtopicData.name}
          </h2>
          <div className="bg-white border border-slate-200 rounded-xl p-8 text-center">
            <div className="w-12 h-12 bg-slate-100 rounded-xl flex items-center justify-center mx-auto mb-3">
              <BookOpen size={24} strokeWidth={1.5} className="text-slate-400" />
            </div>
            <p className="text-sm text-slate-500">
              Las fichas de este subtema se cargarán próximamente.
            </p>
          </div>
        </section>

      </div>
    </main>
  );
}
