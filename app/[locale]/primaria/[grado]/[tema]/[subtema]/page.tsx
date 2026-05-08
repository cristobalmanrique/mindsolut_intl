// app/[locale]/primaria/[grado]/[tema]/[subtema]/page.tsx
// Fuente de datos: seo_subtopics via seo_grade_topic_mapping

import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { BookOpen } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import {
  getGradesStatic,
  getGradeBySlug,
  getTopicsByGradeStatic,
  getTopicBySlug,
  getSubtopicsByTopicStatic,
  getSubtopicBySlug,
} from "@/lib/taxonomy/queries";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";

export const dynamic = "force-dynamic";
export const revalidate = 3600;

export async function generateStaticParams() {
  const params: { locale: string; grado: string; tema: string; subtema: string }[] = [];
  for (const locale of locales) {
    const grades = await getGradesStatic(locale);
    for (const grade of grades) {
      const topics = await getTopicsByGradeStatic(grade.id, locale);
      for (const topic of topics) {
        const subtopics = await getSubtopicsByTopicStatic(topic.topic_id, grade.id, locale);
        for (const subtopic of subtopics) {
          params.push({ locale, grado: grade.slug, tema: topic.slug, subtema: subtopic.slug });
        }
      }
    }
  }
  return params;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string; subtema: string }>;
}): Promise<Metadata> {
  const { locale, grado, tema, subtema } = await params;
  const config = localeConfig[locale as Locale];
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};
  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) return {};
  const subtopicData = await getSubtopicBySlug(subtema, topic.topic_id, grade.id, locale);
  if (!subtopicData) return {};

  return {
    title: `Fichas de ${subtopicData.display_name} para ${grade.name} — PDF gratis | Mindsolut`,
    description: `${subtopicData.display_name} para ${grade.name}. Fichas de ${topic.display_name} descargables en PDF. Imprime y califica con foto. Currículo oficial ${config.country}.`,
  };
}

export default async function SubtemaPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string; subtema: string }>;
}) {
  const { locale, grado, tema, subtema } = await params;

  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();

  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) notFound();

  const subtopicData = await getSubtopicBySlug(subtema, topic.topic_id, grade.id, locale);
  if (!subtopicData) notFound();

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name, href: `/${locale}/primaria/${grado}` },
    { label: topic.display_name, href: `/${locale}/primaria/${grado}/${tema}` },
    { label: subtopicData.display_name },
  ];

  return (
    <main className="min-h-screen bg-ms-bg">
      <div className="max-w-5xl mx-auto px-4 py-8">

        <div className="mb-6">
          <Breadcrumb items={breadcrumbItems} />
        </div>

        <div className="mb-8">
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            {subtopicData.display_name}
          </h1>
          <p className="text-base text-slate-500 mt-1">
            {topic.display_name} · {grade.name}
          </p>
        </div>

        {/* Fichas — placeholder hasta Semana 6 */}
        <section>
          <h2 className="text-lg font-medium text-slate-800 mb-4">
            Fichas de {subtopicData.display_name}
          </h2>
          <div className="bg-white border border-slate-200 rounded-xl p-8 text-center">
            <div className="w-12 h-12 bg-slate-100 rounded-xl flex items-center justify-center mx-auto mb-3">
              <BookOpen size={22} strokeWidth={1.5} className="text-slate-400" />
            </div>
            <p className="text-sm text-slate-500">
              Estamos preparando fichas para este subtema. Vuelve pronto.
            </p>
          </div>
        </section>

      </div>
    </main>
  );
}
