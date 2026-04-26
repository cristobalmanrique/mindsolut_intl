// components/nav/Breadcrumb.tsx
// Breadcrumb con Schema.org BreadcrumbList — obligatorio en todas las páginas de categoría
// Sistema de diseño Mindsolut v1.1: texto slate-500, enlace blue-600, separador slate-300

import Link from "next/link";
import { ChevronRight } from "lucide-react";

export type BreadcrumbItem = {
  label: string;
  href?: string;   // undefined = ítem activo (último, sin enlace)
};

type Props = {
  items: BreadcrumbItem[];
  appUrl?: string;
};

export function Breadcrumb({ items, appUrl = process.env.NEXT_PUBLIC_APP_URL ?? "https://mindsolut.com" }: Props) {
  // Schema.org BreadcrumbList — SEO obligatorio (UX spec sección 9.2)
  const schemaData = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: items.map((item, index) => ({
      "@type": "ListItem",
      position: index + 1,
      name: item.label,
      ...(item.href ? { item: `${appUrl}${item.href}` } : {}),
    })),
  };

  return (
    <>
      {/* Schema.org JSON-LD */}
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(schemaData) }}
      />

      {/* UI del breadcrumb */}
      <nav aria-label="Ruta de navegación">
        <ol className="flex items-center flex-wrap gap-1 text-sm text-slate-500">
          {items.map((item, index) => {
            const isLast = index === items.length - 1;
            return (
              <li key={index} className="flex items-center gap-1">
                {index > 0 && (
                  <ChevronRight
                    size={14}
                    strokeWidth={1.5}
                    className="text-slate-300 shrink-0"
                    aria-hidden
                  />
                )}
                {item.href && !isLast ? (
                  <Link
                    href={item.href}
                    className="hover:text-blue-600 transition-colors"
                  >
                    {item.label}
                  </Link>
                ) : (
                  <span
                    className={isLast ? "text-slate-800 font-medium" : ""}
                    aria-current={isLast ? "page" : undefined}
                  >
                    {item.label}
                  </span>
                )}
              </li>
            );
          })}
        </ol>
      </nav>
    </>
  );
}
