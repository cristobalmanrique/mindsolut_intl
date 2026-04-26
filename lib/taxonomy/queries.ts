// lib/taxonomy/queries.ts
// Esquema actualizado abril 2026:
// grades.educational_level_id → educational_levels.curriculum_id → curricula.country_id → countries.code
// Filtro por país derivado del locale en todas las queries.

import { createClient, createStaticClient } from "@/lib/supabase/server";

// ── Tipos ─────────────────────────────────────────────────────────────────────

export type GradeRow = {
  id: number;
  sort_order: number;
  slug: string;
  name: string;
  educational_level_id: number;
};

export type TopicRow = {
  id: number;
  sort_order: number;
  slug: string;
  name: string;
  description: string | null;
  sense_id: number;
  sense_sort_order: number;
  sense_name: string;
};

export type SubtopicRow = {
  id: number;
  sort_order: number;
  slug: string;
  name: string;
  description: string | null;
  topic_id: number;
  topic_slug: string;
  topic_name: string;
};

// ── Mapeo locale → country code ISO ──────────────────────────────────────────

const localeToCountry: Record<string, string> = {
  "es-es": "ES",
  "es-co": "CO",
  "es-mx": "MX",
  "es-ar": "AR",
  "pt-br": "BR",
};

// ── Helpers ───────────────────────────────────────────────────────────────────

export function slugify(text: string): string {
  return text
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/º|°/g, "")
    .replace(/[^a-z0-9\s-]/g, "")
    .trim()
    .replace(/\s+/g, "-")
    .replace(/-+/g, "-");
}

export function gradeSlug(gradeName: string, locale: string): string {
  const num = gradeName.match(/\d+/)?.[0];
  if (!num) return slugify(gradeName);
  return locale === "pt-br" ? `${num}-ano` : `${num}-primaria`;
}

// ── Query base: IDs de educational_levels para un país ───────────────────────
// Ruta: countries.code → curricula.country_id → educational_levels.curriculum_id

async function getEducationalLevelIds(
  countryCode: string,
  supabase: any
): Promise<number[]> {
  // 1. Obtener curricula del país
  const { data: curriculaData } = await supabase
    .from("curricula")
    .select("id")
    .eq("country_id",
      supabase
        .from("countries")
        .select("id")
        .eq("code", countryCode)
        .single()
    );

  // Query directa más simple — usar RPC o SQL raw no disponible en el cliente JS
  // Hacemos dos queries separadas
  const { data: countryData } = await supabase
    .from("countries")
    .select("id")
    .eq("code", countryCode)
    .single();

  if (!countryData) return [];

  const { data: curricula } = await supabase
    .from("curricula")
    .select("id")
    .eq("country_id", countryData.id);

  if (!curricula?.length) return [];

  const curriculaIds = curricula.map((c: any) => c.id);

  const { data: levels } = await supabase
    .from("educational_levels")
    .select("id")
    .in("curriculum_id", curriculaIds);

  return levels?.map((l: any) => l.id) ?? [];
}

async function getLangId(langCode: string, supabase: any): Promise<number | null> {
  const { data } = await supabase
    .from("languages")
    .select("id")
    .eq("code", langCode)
    .single();
  return data?.id ?? null;
}

// ── Grados ────────────────────────────────────────────────────────────────────

async function fetchGrades(locale: string, supabase: any): Promise<GradeRow[]> {
  const countryCode = localeToCountry[locale] ?? "ES";
  const langCode = locale.split("-")[0];

  const [levelIds, langId] = await Promise.all([
    getEducationalLevelIds(countryCode, supabase),
    getLangId(langCode, supabase),
  ]);

  if (!levelIds.length || !langId) return [];

  const { data, error } = await supabase
    .from("grades")
    .select("id, sort_order, educational_level_id, grade_translations(name, language_id)")
    .in("educational_level_id", levelIds)
    .order("sort_order");

  if (error || !data) return [];

  const rows: GradeRow[] = data
    .map((grade: any) => {
      const trans = grade.grade_translations?.find((t: any) => t.language_id === langId);
      if (!trans) return null;
      return {
        id: grade.id,
        sort_order: grade.sort_order,
        educational_level_id: grade.educational_level_id,
        name: trans.name,
        slug: gradeSlug(trans.name, locale),
      };
    })
    .filter(Boolean) as GradeRow[];

  // Deduplicar por slug
  const seen = new Map<string, GradeRow>();
  for (const row of rows) {
    const existing = seen.get(row.slug);
    if (!existing || row.sort_order < existing.sort_order) {
      seen.set(row.slug, row);
    }
  }

  return Array.from(seen.values()).sort((a, b) => a.sort_order - b.sort_order);
}

export async function getGrades(locale: string): Promise<GradeRow[]> {
  const supabase = await createClient();
  return fetchGrades(locale, supabase);
}

export async function getGradesStatic(locale: string): Promise<GradeRow[]> {
  const supabase = createStaticClient();
  return fetchGrades(locale, supabase);
}

export async function getGradeBySlug(slug: string, locale: string): Promise<GradeRow | null> {
  const grades = await getGrades(locale);
  return grades.find((g) => g.slug === slug) ?? null;
}

export async function getGradeBySlugStatic(slug: string, locale: string): Promise<GradeRow | null> {
  const grades = await getGradesStatic(locale);
  return grades.find((g) => g.slug === slug) ?? null;
}

// ── Temas ─────────────────────────────────────────────────────────────────────
// Los temas se filtran por currículo del país a través de content_senses.curriculum_id

async function fetchTopics(locale: string, supabase: any): Promise<TopicRow[]> {
  const countryCode = localeToCountry[locale] ?? "ES";
  const langCode = locale.split("-")[0];

  const langId = await getLangId(langCode, supabase);
  if (!langId) return [];

  // Obtener curricula del país
  const { data: countryData } = await supabase
    .from("countries")
    .select("id")
    .eq("code", countryCode)
    .single();

  if (!countryData) return [];

  const { data: curricula } = await supabase
    .from("curricula")
    .select("id")
    .eq("country_id", countryData.id);

  if (!curricula?.length) return [];
  const curriculaIds = curricula.map((c: any) => c.id);

  // Obtener sentidos del currículo
  const { data: senses } = await supabase
    .from("content_senses")
    .select("id, sort_order, content_sense_translations(name, language_id)")
    .in("curriculum_id", curriculaIds);

  if (!senses?.length) return [];

  const senseMap = new Map<number, { name: string; sort_order: number }>();
  for (const s of senses) {
    const trans = s.content_sense_translations?.find((t: any) => t.language_id === langId);
    if (trans) senseMap.set(s.id, { name: trans.name, sort_order: s.sort_order });
  }

  const senseIds = senses.map((s: any) => s.id);

  // Obtener temas de esos sentidos
  const { data: topics, error } = await supabase
    .from("content_topics")
    .select("id, sort_order, content_sense_id, content_topic_translations(name, description, language_id)")
    .in("content_sense_id", senseIds)
    .order("sort_order");

  if (error || !topics) return [];

  const rows: TopicRow[] = topics
    .map((topic: any) => {
      const trans = topic.content_topic_translations?.find((t: any) => t.language_id === langId);
      if (!trans) return null;
      const sense = senseMap.get(topic.content_sense_id);
      return {
        id: topic.id,
        sort_order: topic.sort_order,
        slug: slugify(trans.name),
        name: trans.name,
        description: trans.description ?? null,
        sense_id: topic.content_sense_id,
        sense_sort_order: sense?.sort_order ?? 0,
        sense_name: sense?.name ?? "",
      };
    })
    .filter(Boolean) as TopicRow[];

  const seen = new Map<string, TopicRow>();
  for (const row of rows) {
    if (!seen.has(row.slug)) seen.set(row.slug, row);
  }

  return Array.from(seen.values()).sort((a, b) => a.sort_order - b.sort_order);
}

export async function getTopicsByGrade(gradeId: number, locale: string): Promise<TopicRow[]> {
  const supabase = await createClient();
  return fetchTopics(locale, supabase);
}

export async function getTopicsByGradeStatic(gradeId: number, locale: string): Promise<TopicRow[]> {
  const supabase = createStaticClient();
  return fetchTopics(locale, supabase);
}

export async function getTopicBySlug(slug: string, gradeId: number, locale: string): Promise<TopicRow | null> {
  const topics = await getTopicsByGrade(gradeId, locale);
  return topics.find((t) => t.slug === slug) ?? null;
}

export async function getTopicBySlugStatic(slug: string, gradeId: number, locale: string): Promise<TopicRow | null> {
  const topics = await getTopicsByGradeStatic(gradeId, locale);
  return topics.find((t) => t.slug === slug) ?? null;
}

// ── Subtemas ──────────────────────────────────────────────────────────────────

async function fetchSubtopics(topicId: number, locale: string, supabase: any): Promise<SubtopicRow[]> {
  const langCode = locale.split("-")[0];
  const langId = await getLangId(langCode, supabase);
  if (!langId) return [];

  const { data: topicTrans } = await supabase
    .from("content_topic_translations")
    .select("name")
    .eq("content_topic_id", topicId)
    .eq("language_id", langId)
    .single();

  const topicName = topicTrans?.name ?? "";

  const { data, error } = await supabase
    .from("content_subtopics")
    .select("id, sort_order, content_topic_id, content_subtopic_translations(name, description, language_id)")
    .eq("content_topic_id", topicId)
    .order("sort_order");

  if (error || !data) return [];

  const rows: SubtopicRow[] = data
    .map((sub: any) => {
      const trans = sub.content_subtopic_translations?.find((t: any) => t.language_id === langId);
      if (!trans) return null;
      return {
        id: sub.id,
        sort_order: sub.sort_order,
        slug: slugify(trans.name),
        name: trans.name,
        description: trans.description ?? null,
        topic_id: topicId,
        topic_slug: slugify(topicName),
        topic_name: topicName,
      };
    })
    .filter(Boolean) as SubtopicRow[];

  const seen = new Map<string, SubtopicRow>();
  for (const row of rows) {
    if (!seen.has(row.slug)) seen.set(row.slug, row);
  }

  return Array.from(seen.values()).sort((a, b) => a.sort_order - b.sort_order);
}

export async function getSubtopicsByTopic(topicId: number, locale: string): Promise<SubtopicRow[]> {
  const supabase = await createClient();
  return fetchSubtopics(topicId, locale, supabase);
}

export async function getSubtopicsByTopicStatic(topicId: number, locale: string): Promise<SubtopicRow[]> {
  const supabase = createStaticClient();
  return fetchSubtopics(topicId, locale, supabase);
}

export async function getSubtopicBySlug(slug: string, topicId: number, locale: string): Promise<SubtopicRow | null> {
  const subtopics = await getSubtopicsByTopic(topicId, locale);
  return subtopics.find((s) => s.slug === slug) ?? null;
}

export async function getSubtopicBySlugStatic(slug: string, topicId: number, locale: string): Promise<SubtopicRow | null> {
  const subtopics = await getSubtopicsByTopicStatic(topicId, locale);
  return subtopics.find((s) => s.slug === slug) ?? null;
}
