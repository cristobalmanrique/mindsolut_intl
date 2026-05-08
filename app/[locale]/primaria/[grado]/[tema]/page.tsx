// app/[locale]/primaria/[grado]/[tema]/page.tsx
// Fuente de datos: seo_grade_topic_mapping + seo_subtopics

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight, FileText, BookOpen } from "lucide-react";
import { Breadcrumb } from "@/components/nav/Breadcrumb";
import {
  getGradesStatic,
  getGradeBySlug,
  getTopicsByGradeStatic,
  getTopicBySlug,
  getSubtopicsByTopic,
} from "@/lib/taxonomy/queries";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";

export const dynamic = "force-dynamic";
export const revalidate = 3600;

export async function generateStaticParams() {
  const params: { locale: string; grado: string; tema: string }[] = [];
  for (const locale of locales) {
    const grades = await getGradesStatic(locale);
    for (const grade of grades) {
      const topics = await getTopicsByGradeStatic(grade.id, locale);
      for (const topic of topics) {
        params.push({ locale, grado: grade.slug, tema: topic.slug });
      }
    }
  }
  return params;
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string }>;
}): Promise<Metadata> {
  const { locale, grado, tema } = await params;
  const config = localeConfig[locale as Locale];
  const grade = await getGradeBySlug(grado, locale);
  if (!grade) return {};
  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) return {};

  return {
    title: `Fichas de ${topic.display_name} ${grade.name} — PDF gratis | Mindsolut`,
    description: `Fichas de ${topic.display_name} para ${grade.name}. Descarga PDF gratis, imprime y califica con foto. Alineado con el currículo oficial de ${config.country}.`,
  };
}

export default async function TemaPage({
  params,
}: {
  params: Promise<{ locale: string; grado: string; tema: string }>;
}) {
  const { locale, grado, tema } = await params;

  const grade = await getGradeBySlug(grado, locale);
  if (!grade) notFound();

  const topic = await getTopicBySlug(tema, grade.id, locale);
  if (!topic) notFound();

  // Subtemas de este topic × grado con demanda validada
  const subtopics = await getSubtopicsByTopic(topic.topic_id, grade.id, locale);

  const breadcrumbItems = [
    { label: "Inicio", href: `/${locale}` },
    { label: "Primaria", href: `/${locale}/primaria` },
    { label: grade.name, href: `/${locale}/primaria/${grado}` },
    { label: topic.display_name },
  ];

  return (
    <main className="min-h-screen bg-ms-bg">
      <div className="max-w-5xl mx-auto px-4 py-8">

        <div className="mb-6">
          <Breadcrumb items={breadcrumbItems} />
        </div>

        <div className="mb-8">
          <h1 className="text-3xl font-medium text-slate-800 leading-tight capitalize">
            {topic.primary_keyword}
          </h1>
          <p className="text-base text-slate-500 mt-1">
            {grade.name} · Fichas PDF imprimibles
          </p>
        </div>

        {/* Subtemas con demanda */}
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
                  className="group flex items-center justify-between bg-white border border-slate-200 rounded-xl px-4 py-3.5 hover:shadow-sm hover:border-blue-200 transition-all"
                >
                  <div className="flex items-center gap-3">
                    <div className="shrink-0 w-8 h-8 rounded-lg bg-slate-100 flex items-center justify-center">
                      <FileText size={15} strokeWidth={1.5} className="text-slate-400" />
                    </div>
                    <div>
                      <h3 className="text-sm font-medium text-slate-800 group-hover:text-blue-600 transition-colors">
                        {subtopic.display_name}
                      </h3>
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

        {/* Fichas — placeholder hasta Semana 6 */}
        <section>
          <h2 className="text-lg font-medium text-slate-800 mb-4">
            Fichas de {topic.display_name}
          </h2>
          <div className="bg-white border border-slate-200 rounded-xl p-8 text-center">
            <div className="w-12 h-12 bg-slate-100 rounded-xl flex items-center justify-center mx-auto mb-3">
              <BookOpen size={22} strokeWidth={1.5} className="text-slate-400" />
            </div>
            <p className="text-sm text-slate-500">
              Estamos preparando fichas para este tema. Vuelve pronto.
            </p>
          </div>
        </section>

      </div>
    </main>
  );
}
