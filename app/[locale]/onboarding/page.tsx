"use client";
// app/[locale]/onboarding/page.tsx
// UX spec: pregunta de rol post-registro, no bloqueante, descartable.
// Sistema de diseño Mindsolut v1.1

import { useState, useTransition } from "react";
import { useParams, useRouter } from "next/navigation";
import { UserRound, ArrowRight, X } from "lucide-react";
import { switchDefaultRole } from "@/lib/auth/actions";
import type { Locale } from "@/lib/i18n/config";

type Role = "parent" | "teacher";

export default function OnboardingPage() {
  const params = useParams();
  const router = useRouter();
  const locale = params.locale as Locale;

  const [selectedRole, setSelectedRole] = useState<Role>("parent");
  const [isPending, startTransition] = useTransition();

  function handleContinue() {
    startTransition(async () => {
      await switchDefaultRole(selectedRole, locale);
      router.push(`/${locale}/dashboard`);
    });
  }

  function handleSkip() {
    router.push(`/${locale}/dashboard`);
  }

  return (
    <main className="min-h-screen bg-ms-bg flex items-center justify-center px-4">
      <div className="w-full max-w-md">
        <div className="bg-white border border-slate-200 rounded-2xl p-8 shadow-sm">

          {/* Header con botón de saltar */}
          <div className="flex items-start justify-between mb-6">
            <div>
              <h1 className="text-xl font-medium text-slate-800 leading-tight">
                Una pregunta rápida
              </h1>
              <p className="text-sm text-slate-500 mt-1">
                Para personalizar tu experiencia en Mindsolut
              </p>
            </div>
            <button
              onClick={handleSkip}
              className="text-slate-400 hover:text-slate-600 transition-colors p-1"
              aria-label="Saltar"
            >
              <X size={18} strokeWidth={1.5} />
            </button>
          </div>

          <p className="text-sm font-medium text-slate-700 mb-3">
            ¿Cómo usarás Mindsolut principalmente?
          </p>

          <div className="space-y-3 mb-6">
            {[
              {
                role: "parent" as Role,
                label: "Soy padre o madre",
                description: "Busco fichas para repasar en casa con mi hijo",
              },
              {
                role: "teacher" as Role,
                label: "Soy maestro o maestra",
                description: "Busco recursos alineados al currículo para mis clases",
              },
            ].map(({ role, label, description }) => (
              <button
                key={role}
                onClick={() => setSelectedRole(role)}
                className={`w-full flex items-center gap-3.5 p-3.5 rounded-xl border-2 text-left transition-all ${
                  selectedRole === role
                    ? "border-blue-600 bg-blue-50"
                    : "border-slate-200 hover:border-slate-300"
                }`}
              >
                <div className={`shrink-0 w-9 h-9 rounded-lg flex items-center justify-center ${
                  selectedRole === role ? "bg-blue-600 text-white" : "bg-slate-100 text-slate-500"
                }`}>
                  <UserRound size={18} strokeWidth={1.5} />
                </div>
                <div className="flex-1">
                  <div className={`text-sm font-medium ${selectedRole === role ? "text-blue-800" : "text-slate-800"}`}>
                    {label}
                  </div>
                  <div className="text-xs text-slate-500 mt-0.5">{description}</div>
                </div>
                <div className={`shrink-0 w-4 h-4 rounded-full border-2 flex items-center justify-center ${
                  selectedRole === role ? "border-blue-600 bg-blue-600" : "border-slate-300"
                }`}>
                  {selectedRole === role && <div className="w-1.5 h-1.5 rounded-full bg-white" />}
                </div>
              </button>
            ))}
          </div>

          <p className="text-xs text-slate-400 mb-5">
            Puedes tener ambos roles y cambiar entre ellos en cualquier momento.
          </p>

          <button
            onClick={handleContinue} disabled={isPending}
            className="w-full flex items-center justify-center gap-2 px-5 py-2.5 bg-blue-600 hover:bg-blue-700 active:scale-[0.98] text-white text-sm font-medium rounded-xl transition-colors disabled:opacity-50"
          >
            {isPending ? "Configurando..." : "Continuar"}
            {!isPending && <ArrowRight size={16} strokeWidth={1.5} />}
          </button>

          <button
            onClick={handleSkip}
            className="w-full mt-3 py-2 text-sm text-slate-400 hover:text-slate-600 transition-colors"
          >
            Saltar por ahora
          </button>
        </div>
      </div>
    </main>
  );
}
