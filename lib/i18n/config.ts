// lib/i18n/config.ts
// Configuración central de locales — importar desde aquí en todo el proyecto

export const locales = ["es-es", "es-co", "es-mx", "es-ar", "pt-br"] as const;
export type Locale = (typeof locales)[number];

export const defaultLocale: Locale = "es-es";

// Metadatos por locale para SEO y UI
export const localeConfig: Record<
  Locale,
  {
    label: string;
    country: string;
    countryCode: string;
    language: string;
    currency: string;
    flag: string;
  }
> = {
  "es-es": {
    label: "España",
    country: "España",
    countryCode: "ES",
    language: "es",
    currency: "EUR",
    flag: "🇪🇸",
  },
  "es-co": {
    label: "Colombia",
    country: "Colombia",
    countryCode: "CO",
    language: "es",
    currency: "COP",
    flag: "🇨🇴",
  },
  "es-mx": {
    label: "México",
    country: "México",
    countryCode: "MX",
    language: "es",
    currency: "MXN",
    flag: "🇲🇽",
  },
  "es-ar": {
    label: "Argentina",
    country: "Argentina",
    countryCode: "AR",
    language: "es",
    currency: "ARS",
    flag: "🇦🇷",
  },
  "pt-br": {
    label: "Brasil",
    country: "Brasil",
    countryCode: "BR",
    language: "pt",
    currency: "BRL",
    flag: "🇧🇷",
  },
};

// Verifica si un string es un locale válido
export function isValidLocale(locale: string): locale is Locale {
  return locales.includes(locale as Locale);
}

// Detecta el locale más apropiado desde el header Accept-Language
export function detectLocale(acceptLanguage: string | null): Locale {
  if (!acceptLanguage) return defaultLocale;

  const preferred = acceptLanguage
    .split(",")
    .map((lang) => lang.split(";")[0].trim().toLowerCase());

  // Mapeo de códigos de idioma a locales de la plataforma
  const languageToLocale: Record<string, Locale> = {
    "es-es": "es-es",
    "es-co": "es-co",
    "es-mx": "es-mx",
    "es-ar": "es-ar",
    "pt-br": "pt-br",
    es: "es-es", // español genérico → España por defecto
    pt: "pt-br", // portugués genérico → Brasil
  };

  for (const lang of preferred) {
    if (languageToLocale[lang]) return languageToLocale[lang];
  }

  return defaultLocale;
}
