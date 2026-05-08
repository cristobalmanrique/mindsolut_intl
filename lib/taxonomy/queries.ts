// lib/taxonomy/queries.ts
// Fuente de verdad: seo_grade_topic_mapping + seo_subtopics (Capa SEO)
// La Capa 1 curricular (content_topics, content_subtopics) solo se usa
// para enrichment (descripciones, schema.org, alineación LOMLOE) — no para navegación.
//
// Mapeo locale → curriculum_id (verificado en BD abril 2026):
//   es-es → ES → curriculum_id = 2  (LOMLOE)
//   pt-br → BR → curriculum_id = 3  (BNCC)
//   es-ar → AR → curriculum_id = 4  (NAP)
//   es-cl → CL → curriculum_id = 5  (Bases Curriculares) — locale pendiente de confirmar
//   es-co → CO → curriculum_id = 6  (EBC)
//   es-mx → MX → curriculum_id = 7  (NEM)
//   es-ec → EC → curriculum_id = 9  (EGB) — locale pendiente de confirmar
//   es-pe → PE → curriculum_id = 11 (CNEB) — locale pendiente de confirmar
// NOTA: Solo es-es tiene seo_grade_topic_mapping poblado para MVP.
// Los demás se activan cuando el especialista SEO cargue sus tablas.

import { createClient, createStaticClient } from "@/lib/supabase/server";

// ── Tipos ─────────────────────────────────────────────────────────────────────

export type GradeRow = {
  id: number;
  sort_order: number;
  slug: string;       // "1-primaria", "2-primaria", etc.
  name: string;       // "1º de Primaria"
};

export type TopicRow = {
  id: number;               // seo_grade_topic_mapping.id
  grade_id: number;
  topic_id: number;         // content_topics.id — para enrichment
  seo_subtopic_id: number | null;
  slug: string;             // slug SEO — define la URL
  primary_keyword: string;  // "multiplicaciones 3 primaria"
  search_volume: number;
  keyword_intent: string;
  display_name: string;     // display_name_es de seo_subtopics, o nombre del topic
};

export type SubtopicRow = {
  id: number;               // seo_subtopics.id
  mapping_id: number;       // seo_grade_topic_mapping.id que lo referencia
  slug: string;
  display_name: string;
  search_volume: number;
  topic_slug: string;       // slug del tema padre en ese grado
};

// ── Mapeo locale → curriculum_id ─────────────────────────────────────────────

const localeToCurriculumId: Record<string, number> = {
  "es-es": 2,   // LOMLOE — España ← único con seo_grade_topic_mapping poblado en MVP
  "pt-br": 3,   // BNCC — Brasil
  "es-ar": 4,   // NAP — Argentina
  "es-cl": 5,   // Bases Curriculares — Chile (locale pendiente de confirmar)
  "es-co": 6,   // EBC — Colombia
  "es-mx": 7,   // NEM — México
  "es-ec": 9,   // EGB — Ecuador (locale pendiente de confirmar)
  "es-pe": 11,  // CNEB — Perú (locale pendiente de confirmar)
};

// ── Helper: slug de grado desde nombre ───────────────────────────────────────

export function gradeSlug(gradeName: string, locale: string): string {
  const num = gradeName.match(/\d+/)?.[0];
  if (!num) return gradeName.toLowerCase().replace(/\s+/g, "-");
  return locale === "pt-br" ? `${num}-ano` : `${num}-primaria`;
}

// ── Grados ────────────────────────────────────────────────────────────────────
// Los grados se obtienen desde grades JOIN seo_grade_topic_mapping
// Solo se muestran grados que tienen al menos una entrada activa en seo_grade_topic_mapping

async function fetchGrades(locale: string, supabase: any): Promise<GradeRow[]> {
  const curriculumId = localeToCurriculumId[locale];
  if (!curriculumId) return [];

  const langCode = locale.split("-")[0];

  // IDs de grados que tienen al menos una entrada activa en seo_grade_topic_mapping
  const { data: mappingData } = await supabase
    .from("seo_grade_topic_mapping")
    .select("grade_id")
    .eq("curriculum_id", curriculumId)
    .eq("is_active", true);

  if (!mappingData?.length) return [];

  const gradeIds = [...new Set(mappingData.map((r: any) => r.grade_id))];

  // Obtener language_id
  const { data: langData } = await supabase
    .from("languages")
    .select("id")
    .eq("code", langCode)
    .single();

  if (!langData) return [];

  // Obtener grados con sus traducciones
  const { data, error } = await supabase
    .from("grades")
    .select("id, sort_order, grade_translations(name, language_id)")
    .in("id", gradeIds)
    .order("sort_order");

  if (error || !data) return [];

  const rows: GradeRow[] = data
    .map((grade: any) => {
      const trans = grade.grade_translations?.find(
        (t: any) => t.language_id === langData.id
      );
      if (!trans) return null;
      return {
        id: grade.id,
        sort_order: grade.sort_order,
        name: trans.name,
        slug: gradeSlug(trans.name, locale),
      };
    })
    .filter(Boolean) as GradeRow[];

  return rows.sort((a, b) => a.sort_order - b.sort_order);
}

export async function getGrades(locale: string): Promise<GradeRow[]> {
  const supabase = await createClient();
  return fetchGrades(locale, supabase);
}

export async function getGradesStatic(locale: string): Promise<GradeRow[]> {
  const supabase = createStaticClient();
  return fetchGrades(locale, supabase);
}

export async function getGradeBySlug(
  slug: string,
  locale: string
): Promise<GradeRow | null> {
  const grades = await getGrades(locale);
  return grades.find((g) => g.slug === slug) ?? null;
}

export async function getGradeBySlugStatic(
  slug: string,
  locale: string
): Promise<GradeRow | null> {
  const grades = await getGradesStatic(locale);
  return grades.find((g) => g.slug === slug) ?? null;
}

// ── Temas por grado ───────────────────────────────────────────────────────────
// Lee seo_grade_topic_mapping — una fila = una página = un slug de URL
// Cuando seo_subtopic_id IS NOT NULL, el display_name viene de seo_subtopics
// Cuando es NULL, viene del nombre del content_topic (traducido)
// Orden: alfabético por slug (decisión editorial)

async function fetchTopicsByGrade(
  gradeId: number,
  locale: string,
  supabase: any
): Promise<TopicRow[]> {
  const curriculumId = localeToCurriculumId[locale];
  if (!curriculumId) return [];

  const langCode = locale.split("-")[0];

  // Obtener language_id
  const { data: langData } = await supabase
    .from("languages")
    .select("id")
    .eq("code", langCode)
    .single();
  if (!langData) return [];

  // Entradas activas para este grado y currículo
  const { data: mappings, error } = await supabase
    .from("seo_grade_topic_mapping")
    .select("id, grade_id, topic_id, seo_subtopic_id, primary_keyword, slug, search_volume, keyword_intent")
    .eq("curriculum_id", curriculumId)
    .eq("grade_id", gradeId)
    .eq("is_active", true)
    .order("slug"); // orden alfabético

  if (error || !mappings?.length) return [];

  // Obtener seo_subtopics para los que tienen seo_subtopic_id
  const seoSubtopicIds = mappings
    .filter((m: any) => m.seo_subtopic_id)
    .map((m: any) => m.seo_subtopic_id);

  const seoSubtopicMap = new Map<number, string>();
  if (seoSubtopicIds.length) {
    const { data: seoSubs } = await supabase
      .from("seo_subtopics")
      .select("id, display_name_es")
      .in("id", seoSubtopicIds);

    for (const s of seoSubs || []) {
      seoSubtopicMap.set(s.id, s.display_name_es);
    }
  }

  // Obtener nombres de content_topics para los que NO tienen seo_subtopic_id
  const topicIds = [...new Set(mappings.map((m: any) => m.topic_id))];
  const topicNameMap = new Map<number, string>();

  const { data: topicTrans } = await supabase
    .from("content_topic_translations")
    .select("content_topic_id, name")
    .in("content_topic_id", topicIds)
    .eq("language_id", langData.id);

  for (const t of topicTrans || []) {
    topicNameMap.set(t.content_topic_id, t.name);
  }

  return mappings.map((m: any) => ({
    id: m.id,
    grade_id: m.grade_id,
    topic_id: m.topic_id,
    seo_subtopic_id: m.seo_subtopic_id,
    slug: m.slug,
    primary_keyword: m.primary_keyword,
    search_volume: m.search_volume,
    keyword_intent: m.keyword_intent,
    display_name: m.seo_subtopic_id
      ? (seoSubtopicMap.get(m.seo_subtopic_id) ?? m.slug)
      : (topicNameMap.get(m.topic_id) ?? m.slug),
  }));
}

export async function getTopicsByGrade(
  gradeId: number,
  locale: string
): Promise<TopicRow[]> {
  const supabase = await createClient();
  return fetchTopicsByGrade(gradeId, locale, supabase);
}

export async function getTopicsByGradeStatic(
  gradeId: number,
  locale: string
): Promise<TopicRow[]> {
  const supabase = createStaticClient();
  return fetchTopicsByGrade(gradeId, locale, supabase);
}

export async function getTopicBySlug(
  slug: string,
  gradeId: number,
  locale: string
): Promise<TopicRow | null> {
  const topics = await getTopicsByGrade(gradeId, locale);
  return topics.find((t) => t.slug === slug) ?? null;
}

export async function getTopicBySlugStatic(
  slug: string,
  gradeId: number,
  locale: string
): Promise<TopicRow | null> {
  const topics = await getTopicsByGradeStatic(gradeId, locale);
  return topics.find((t) => t.slug === slug) ?? null;
}

// ── Subtemas por topic × grado ────────────────────────────────────────────────
// Lee seo_grade_topic_mapping donde seo_subtopic_id IS NOT NULL
// para el topic_id y grade_id dados — son los subtemas con demanda validada

async function fetchSubtopicsByTopic(
  topicId: number,
  gradeId: number,
  locale: string,
  supabase: any
): Promise<SubtopicRow[]> {
  const curriculumId = localeToCurriculumId[locale];
  if (!curriculumId) return [];

  // Entradas que tienen seo_subtopic_id para este topic y grado
  const { data: mappings, error } = await supabase
    .from("seo_grade_topic_mapping")
    .select("id, seo_subtopic_id, slug")
    .eq("curriculum_id", curriculumId)
    .eq("grade_id", gradeId)
    .eq("topic_id", topicId)
    .eq("is_active", true)
    .not("seo_subtopic_id", "is", null)
    .order("slug");

  if (error || !mappings?.length) return [];

  const seoSubtopicIds = mappings.map((m: any) => m.seo_subtopic_id);

  const { data: seoSubs } = await supabase
    .from("seo_subtopics")
    .select("id, slug, display_name_es, search_volume")
    .in("id", seoSubtopicIds)
    .eq("is_active", true);

  const seoSubMap = new Map<number, any>();
  for (const s of seoSubs || []) seoSubMap.set(s.id, s);

  // Obtener el slug del tema padre en este grado
  const { data: parentMapping } = await supabase
    .from("seo_grade_topic_mapping")
    .select("slug")
    .eq("curriculum_id", curriculumId)
    .eq("grade_id", gradeId)
    .eq("topic_id", topicId)
    .is("seo_subtopic_id", null)
    .eq("is_active", true)
    .single();

  const topicSlug = parentMapping?.slug ?? "";

  return mappings
    .map((m: any) => {
      const sub = seoSubMap.get(m.seo_subtopic_id);
      if (!sub) return null;
      return {
        id: sub.id,
        mapping_id: m.id,
        slug: sub.slug,
        display_name: sub.display_name_es,
        search_volume: sub.search_volume,
        topic_slug: topicSlug,
      };
    })
    .filter(Boolean) as SubtopicRow[];
}

export async function getSubtopicsByTopic(
  topicId: number,
  gradeId: number,
  locale: string
): Promise<SubtopicRow[]> {
  const supabase = await createClient();
  return fetchSubtopicsByTopic(topicId, gradeId, locale, supabase);
}

export async function getSubtopicsByTopicStatic(
  topicId: number,
  gradeId: number,
  locale: string
): Promise<SubtopicRow[]> {
  const supabase = createStaticClient();
  return fetchSubtopicsByTopic(topicId, gradeId, locale, supabase);
}

export async function getSubtopicBySlug(
  slug: string,
  topicId: number,
  gradeId: number,
  locale: string
): Promise<SubtopicRow | null> {
  const subtopics = await getSubtopicsByTopic(topicId, gradeId, locale);
  return subtopics.find((s) => s.slug === slug) ?? null;
}

export async function getSubtopicBySlugStatic(
  slug: string,
  topicId: number,
  gradeId: number,
  locale: string
): Promise<SubtopicRow | null> {
  const subtopics = await getSubtopicsByTopicStatic(topicId, gradeId, locale);
  return subtopics.find((s) => s.slug === slug) ?? null;
}
