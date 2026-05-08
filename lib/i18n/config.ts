// lib/i18n/config.ts
// Configuración central de locales — importar desde aquí en todo el proyecto
// Última actualización: abril 2026 — agregados CL, EC, PE

export const locales = [
  "es-es",
  "es-co",
  "es-mx",
  "es-ar",
  "es-cl",
  "es-ec",
  "es-pe",
  "pt-br",
] as const;

export type Locale = (typeof locales)[number];

export const defaultLocale: Locale = "es-es";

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
  "es-cl": {
    label: "Chile",
    country: "Chile",
    countryCode: "CL",
    language: "es",
    currency: "CLP",
    flag: "🇨🇱",
  },
  "es-ec": {
    label: "Ecuador",
    country: "Ecuador",
    countryCode: "EC",
    language: "es",
    currency: "USD",
    flag: "🇪🇨",
  },
  "es-pe": {
    label: "Perú",
    country: "Perú",
    countryCode: "PE",
    language: "es",
    currency: "PEN",
    flag: "🇵🇪",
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

export function isValidLocale(locale: string): locale is Locale {
  return locales.includes(locale as Locale);
}

export function detectLocale(acceptLanguage: string | null): Locale {
  if (!acceptLanguage) return defaultLocale;

  const preferred = acceptLanguage
    .split(",")
    .map((lang) => lang.split(";")[0].trim().toLowerCase());

  const languageToLocale: Record<string, Locale> = {
    "es-es": "es-es",
    "es-co": "es-co",
    "es-mx": "es-mx",
    "es-ar": "es-ar",
    "es-cl": "es-cl",
    "es-ec": "es-ec",
    "es-pe": "es-pe",
    "pt-br": "pt-br",
    es: "es-es",   // español genérico → España
    pt: "pt-br",   // portugués genérico → Brasil
  };

  for (const lang of preferred) {
    if (languageToLocale[lang]) return languageToLocale[lang];
  }

  return defaultLocale;
}
