"use client";
// app/error.tsx
// Error boundary global — captura errores no manejados en producción
// Sistema de diseño Mindsolut v1.1

import { useEffect } from "react";
import { TriangleAlert, RefreshCw, Home } from "lucide-react";

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  useEffect(() => {
    // Log del error — en producción enviar a Posthog o Sentry
    console.error("Global error:", error);
  }, [error]);

  return (
    <main className="min-h-screen bg-ms-bg flex items-center justify-center px-4">
      <div className="max-w-md w-full text-center">

        {/* Ícono */}
        <div className="w-16 h-16 bg-red-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
          <TriangleAlert size={28} strokeWidth={1.5} className="text-red-500" />
        </div>

        {/* Logo */}
        <div className="mb-6">
          <span className="text-xl font-semibold text-slate-800 tracking-tight">
            mind<span className="text-blue-600">solut</span>
          </span>
        </div>

        <h1 className="text-2xl font-medium text-slate-800 mb-2">
          Algo salió mal
        </h1>
        <p className="text-slate-500 text-base mb-8 leading-relaxed">
          Ocurrió un error inesperado. Puedes intentar de nuevo o volver al inicio.
        </p>

        {/* Acciones */}
        <div className="flex flex-col sm:flex-row gap-3 justify-center">
          <button
            onClick={reset}
            className="flex items-center justify-center gap-2 px-5 py-2.5 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-xl transition-colors"
          >
            <RefreshCw size={16} strokeWidth={1.5} />
            Intentar de nuevo
          </button>
          <a
            href="/"
            className="flex items-center justify-center gap-2 px-5 py-2.5 border border-slate-200 bg-white hover:bg-slate-50 text-slate-700 text-sm font-medium rounded-xl transition-colors"
          >
            <Home size={16} strokeWidth={1.5} />
            Ir al inicio
          </a>
        </div>

        {/* Digest para soporte técnico */}
        {error.digest && (
          <p className="text-xs text-slate-300 mt-8">
            Código de error: {error.digest}
          </p>
        )}
      </div>
    </main>
  );
}
