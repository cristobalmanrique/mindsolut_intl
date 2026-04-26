// app/[locale]/primaria/[grado]/[tema]/page.tsx
// Página de tema: /[locale]/primaria/[grado]/[tema]/
// Muestra subtemas, fichas del tema y sección de ejercicios de muestra
export const dynamic = "force-dynamic";
export const revalidate = 3600; // revalidar cada hora

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight, FileText, BookOpen } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";

import { getGradesStatic, getGradeBySlug, getTopicsByGradeStatic, getTopicBySlug, getSubtopicsByTopicStatic } from "@/lib/taxonomy/queries";


// Colores por sentido — sistema de diseño Mindsolut v1.1 sección 1.2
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
  params: Promise<{ locale: string; grado: string; tema: string }>;
}): Promise<Metadata> {
  const {grado, tema } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};
  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) return {};

  // Schema LearningResource — SEO obligatorio (UX spec sección 9.2)
  const schemaLearningResource = {
    "@context": "https://schema.org",
    "@type": "LearningResource",
    name: `${topic.name} — ${grade.name}`,
    description: topic.description,
    educationalLevel: grade.name,
    teaches: topic.name,
    inLanguage: config.language === "pt" ? "pt-BR" : `${config.language}-${config.countryCode}`,
    learningResourceType: "worksheet",
    provider: { "@type": "Organization", name: "Mindsolut", url: "https://mindsolut.com" },
  };

  return {
    title: `${topic.name} ${grade.name} — Fichas y ejercicios PDF`,
    description: `Fichas de ${topic.name} para ${grade.name}. Descarga PDF gratis, corrección automática por foto. Alineado a ${locale === "es-es" ? "LOMLOE" : locale === "es-co" ? "Estándares MEN" : "currículo oficial"}.`,
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => {
          const num = grado.match(/\d+/)?.[0];
          const gradeSlug = l === "pt-br" ? `${num}-ano` : grado;
          return [
            localeConfig[l].language === "pt" ? "pt-BR" : `${localeConfig[l].language}-${localeConfig[l].countryCode}`,
            `/${l}/primaria/${gradeSlug}/${tema}`,
          ];
        })
      ),
    },
    other: {
      "script:ld+json": JSON.stringify(schemaLearningResource),
    },
  };
}

export default async function TemaPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string }>;
}) {
  const {grado, tema } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();

  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) notFound();

  const subtopics = await getSubtopicsByTopicStatic(topic.id, locale);
  const colors = senseColors[topic.sense_sort_order] || senseColors[1];

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name, href: `/${locale}/primaria/${grado}` },
    { label: topic.name },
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
          {/* Badge de sentido — viene de BD, no hardcodeado */}
          <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium mb-3 ${colors.bg} ${colors.text}`}>
            {topic.sense_name}
          </span>
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            {topic.name} — {grade.name}
          </h1>
          {topic.description && (
            <p className="text-base text-slate-500 mt-2 leading-relaxed">
              {topic.description}
            </p>
          )}
        </div>

        {/* Subtemas disponibles */}
        {subtopics.length > 0 && (
          <section className="mb-10">
            <h2 className="text-lg font-medium text-slate-800 mb-4">
              Subtemas
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              {subtopics.map((subtopic) => (
                <Link
                  key={subtopic.id}
                  href={`/${locale}/primaria/${grado}/${tema}/${subtopic.slug}`}
                  className="group flex items-center justify-between bg-white border border-slate-200 rounded-xl px-4 py-3.5 hover:shadow-sm hover:border-slate-300 transition-all"
                >
                  <div className="flex items-center gap-3">
                    <div className="shrink-0 w-8 h-8 rounded-lg bg-slate-100 flex items-center justify-center">
                      <FileText size={16} strokeWidth={1.5} className="text-slate-400" />
                    </div>
                    <div>
                      <h3 className="text-sm font-medium text-slate-800 group-hover:text-blue-600 transition-colors">
                        {subtopic.name}
                      </h3>
                      {subtopic.description && (
                        <p className="text-xs text-slate-500 mt-0.5 line-clamp-1">
                          {subtopic.description}
                        </p>
                      )}
                    </div>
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
        )}

        {/* Fichas del tema — placeholder hasta Semana 6 */}
        <section className="mb-10">
          <h2 className="text-lg font-medium text-slate-800 mb-4">
            Fichas de {topic.name}
          </h2>
          <div className="bg-white border border-slate-200 rounded-xl p-8 text-center">
            <div className="w-12 h-12 bg-slate-100 rounded-xl flex items-center justify-center mx-auto mb-3">
              <BookOpen size={24} strokeWidth={1.5} className="text-slate-400" />
            </div>
            <p className="text-sm text-slate-500">
              Las fichas de este tema se cargarán próximamente.
            </p>
          </div>
        </section>

      </div>
    </main>
  );
}
