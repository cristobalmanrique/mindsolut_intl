// app/[locale]/layout.tsx
// Layout raíz para todas las rutas localizadas
// Incluye: fuentes, providers, metadata base

import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import { PosthogProvider } from "@/components/providers/PosthogProvider";
import { locales, localeConfig } from "@/lib/i18n/config";
import type { Locale } from "@/lib/i18n/config";
import "../globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

// Genera los parámetros estáticos para todos los locales
export async function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

// Metadata base — se sobreescribe en cada página
export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: Locale }>;
}): Promise<Metadata> {
  const { locale } = await params;
  const config = localeConfig[locale];

  return {
    title: {
      template: "%s | Mindsolut",
      default: "Fichas de matemáticas para primaria | Mindsolut",
    },
    description:
      "Fichas de matemáticas para primaria descargables en PDF. Calificación automática por foto. Para padres y maestros.",
    metadataBase: new URL(
      process.env.NEXT_PUBLIC_APP_URL ?? "https://mindsolut.com"
    ),
    alternates: {
      languages: Object.fromEntries(
        locales.map((l) => [
          localeConfig[l].language === "pt" ? "pt-BR" : `${localeConfig[l].language}-${localeConfig[l].countryCode}`,
          `/${l}`,
        ])
      ),
    },
    openGraph: {
      siteName: "Mindsolut",
      locale: config.language === "pt" ? "pt_BR" : `${config.language}_${config.countryCode}`,
    },
  };
}

export default async function LocaleLayout({
  children,
  params,
}: {
  children: React.ReactNode;
  params: Promise<{ locale: Locale }>;
}) {
  const { locale } = await params;
  const config = localeConfig[locale];

  return (
    <html
      lang={config.language === "pt" ? "pt-BR" : `${config.language}-${config.countryCode}`}
      className={`${geistSans.variable} ${geistMono.variable}`}
    >
      <body className="antialiased bg-white text-gray-900 min-h-screen">
        <PosthogProvider>
          {children}
        </PosthogProvider>
      </body>
    </html>
  );
}
