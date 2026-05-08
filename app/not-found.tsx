// app/not-found.tsx
// Página 404 global — se activa cuando notFound() es llamado o la URL no existe
// Sistema de diseño Mindsolut v1.1

import Link from "next/link";
import { Search, Home, BookOpen } from "lucide-react";

export default function NotFound() {
  return (
    <main className="min-h-screen bg-ms-bg flex items-center justify-center px-4">
      <div className="max-w-md w-full text-center">

        {/* Número 404 */}
        <div className="mb-6">
          <span className="text-8xl font-bold text-blue-100 select-none">
            404
          </span>
        </div>

        {/* Logo */}
        <div className="mb-6">
          <span className="text-xl font-semibold text-slate-800 tracking-tight">
            mind<span className="text-blue-600">solut</span>
          </span>
        </div>

        <h1 className="text-2xl font-medium text-slate-800 mb-2">
          Página no encontrada
        </h1>
        <p className="text-slate-500 text-base mb-8 leading-relaxed">
          Esta página no existe o fue movida. Puedes volver al inicio o explorar los recursos disponibles.
        </p>

        {/* Acciones */}
        <div className="flex flex-col sm:flex-row gap-3 justify-center">
          <Link
            href="/"
            className="flex items-center justify-center gap-2 px-5 py-2.5 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-xl transition-colors"
          >
            <Home size={16} strokeWidth={1.5} />
            Ir al inicio
          </Link>
          <Link
            href="/es-es/primaria"
            className="flex items-center justify-center gap-2 px-5 py-2.5 border border-slate-200 bg-white hover:bg-slate-50 text-slate-700 text-sm font-medium rounded-xl transition-colors"
          >
            <BookOpen size={16} strokeWidth={1.5} />
            Ver fichas
          </Link>
        </div>
      </div>
    </main>
  );
}
