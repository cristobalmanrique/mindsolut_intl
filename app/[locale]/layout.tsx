// app/[locale]/layout.tsx
// Layout raíz para todas las rutas localizadas
// Fuentes: Inter (UI) + Nunito (contenido educativo) — sistema de diseño Mindsolut v1.1

import type { Metadata } from "next";
import { Inter, Nunito } from "next/font/google";
import { PosthogProvider } from "@/components/providers/PosthogProvider";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";
import "../globals.css";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
  display: "swap",
});

const nunito = Nunito({
  subsets: ["latin"],
  variable: "--font-nunito",
  display: "swap",
});

export async function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  // const { locale: localeParam } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;
  const config = localeConfig[locale];

  return {
    title: {
      template: "%s | Mindsolut",
      default: "Fichas educativas para primaria | Mindsolut",
    },
    description:
      "Recursos educativos para primaria descargables en PDF. Calificación automática por foto. Para padres y maestros.",
    metadataBase: new URL(
      process.env.NEXT_PUBLIC_APP_URL ?? "https://mindsolut.com"
    ),
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => [
          localeConfig[l].language === "pt"
            ? "pt-BR"
            : `${localeConfig[l].language}-${localeConfig[l].countryCode}`,
          `/${l}`,
        ])
      ),
    },
    openGraph: {
      siteName: "Mindsolut",
      locale:
        config.language === "pt"
          ? "pt_BR"
          : `${config.language}_${config.countryCode}`,
    },
  };
}

export default async function LocaleLayout({
  children,
  params,
}: {
  children: React.ReactNode;
  params: Promise<{ locale: string }>;
}) {
//  const { locale } = await params;
  const { locale: localeParam } = await params;
  const locale = localeParam as Locale;

  const config = localeConfig[locale];

  return (
    <html
      lang={
        config.language === "pt"
          ? "pt-BR"
          : `${config.language}-${config.countryCode}`
      }
      className={`${inter.variable} ${nunito.variable}`}
    >
      <body className="font-sans antialiased bg-ms-bg text-slate-800 min-h-screen">
        <PosthogProvider>{children}</PosthogProvider>
      </body>
    </html>
  );
}
