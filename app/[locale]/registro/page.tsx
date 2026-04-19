"use client";
// app/[locale]/registro/page.tsx
// Sistema de diseño Mindsolut v1.1
// UX spec: rol post-registro, no bloqueante. Primera descarga no cuenta contra límite.

import { useState, useTransition } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { UserRound, Mail, Lock, AlertCircle, CheckCircle } from "lucide-react";
import { signUpWithEmail, signInWithGoogle } from "@/lib/auth/actions";
import type { Locale } from "@/lib/i18n/config";

type Role = "parent" | "teacher";

const roleOptions: { role: Role; icon: React.ReactNode; label: string; description: string }[] = [
  {
    role: "parent",
    icon: <UserRound size={20} strokeWidth={1.5} />,
    label: "Soy padre o madre",
    description: "Busco fichas para repasar en casa con mi hijo",
  },
  {
    role: "teacher",
    icon: <UserRound size={20} strokeWidth={1.5} />,
    label: "Soy maestro o maestra",
    description: "Busco recursos alineados al currículo para mis clases",
  },
];

export default function RegistroPage() {
  const params = useParams();
  const locale = params.locale as Locale;

  const [selectedRole, setSelectedRole] = useState<Role>("parent");
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");
  const [isPending, startTransition] = useTransition();

  async function handleRegister(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(""); setSuccess("");
    const formData = new FormData(e.currentTarget);
    formData.set("defaultRole", selectedRole);
    formData.set("locale", locale);
    startTransition(async () => {
      const result = await signUpWithEmail(formData);
      if (result?.error) setError(result.error);
      if (result?.success) setSuccess(result.success);
    });
  }

  async function handleGoogle() {
    setError("");
    startTransition(async () => { await signInWithGoogle(locale); });
  }

  return (
    <main className="min-h-screen bg-ms-bg flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-md">

        {/* Logo */}
        <div className="text-center mb-8">
          <Link href={`/${locale}`} className="inline-block">
            <span className="text-2xl font-semibold text-slate-800 tracking-tight">
              mind<span className="text-blue-600">solut</span>
            </span>
          </Link>
          <p className="text-sm text-slate-500 mt-1">
            Crea tu cuenta gratuita
          </p>
        </div>

        <div className="bg-white border border-slate-200 rounded-2xl p-8 shadow-sm">
          <h1 className="text-2xl font-medium text-slate-800 leading-tight mb-1">
            Crear cuenta
          </h1>
          <p className="text-sm text-slate-500 mb-6">
            5 fichas gratis al mes · Sin tarjeta de crédito
          </p>

          {/* Feedback */}
          {error && (
            <div className="mb-5 flex items-start gap-2.5 p-3.5 bg-red-50 border border-red-100 rounded-xl text-sm text-red-800">
              <AlertCircle size={16} strokeWidth={1.5} className="mt-0.5 shrink-0" />
              {error}
            </div>
          )}
          {success && (
            <div className="mb-5 flex items-start gap-2.5 p-3.5 bg-emerald-50 border border-emerald-100 rounded-xl text-sm text-emerald-800">
              <CheckCircle size={16} strokeWidth={1.5} className="mt-0.5 shrink-0" />
              {success}
            </div>
          )}

          {/* Selector de rol — no bloqueante según UX spec */}
          <div className="mb-6">
            <p className="text-sm font-medium text-slate-700 mb-2.5">
              ¿Cómo usarás Mindsolut principalmente?
            </p>
            <div className="space-y-2.5">
              {roleOptions.map(({ role, label, description }) => (
                <button
                  key={role}
                  type="button"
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
                  <div>
                    <div className={`text-sm font-medium ${selectedRole === role ? "text-blue-800" : "text-slate-800"}`}>
                      {label}
                    </div>
                    <div className="text-xs text-slate-500 mt-0.5">{description}</div>
                  </div>
                  <div className={`ml-auto shrink-0 w-4 h-4 rounded-full border-2 flex items-center justify-center ${
                    selectedRole === role ? "border-blue-600 bg-blue-600" : "border-slate-300"
                  }`}>
                    {selectedRole === role && (
                      <div className="w-1.5 h-1.5 rounded-full bg-white" />
                    )}
                  </div>
                </button>
              ))}
            </div>
            <p className="text-xs text-slate-400 mt-2">
              Puedes cambiar esto en cualquier momento desde tu perfil.
            </p>
          </div>

          {/* Google OAuth */}
          <button
            onClick={handleGoogle} disabled={isPending}
            className="w-full flex items-center justify-center gap-3 border border-slate-200 rounded-xl py-2.5 px-4 text-sm font-medium text-slate-700 hover:bg-slate-50 transition-colors disabled:opacity-50 mb-4"
          >
            <svg className="w-4 h-4 shrink-0" viewBox="0 0 24 24">
              <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"/>
              <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
              <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"/>
              <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"/>
            </svg>
            Registrarme con Google
          </button>

          {/* Separador */}
          <div className="flex items-center gap-3 mb-4">
            <div className="flex-1 h-px bg-slate-200" />
            <span className="text-xs text-slate-400">o con email</span>
            <div className="flex-1 h-px bg-slate-200" />
          </div>

          {/* Formulario */}
          <form onSubmit={handleRegister} className="space-y-4">
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-sm font-medium text-slate-700 mb-1.5">
                  Nombre <span className="text-red-500">*</span>
                </label>
                <input
                  name="firstName" type="text" required autoComplete="given-name"
                  placeholder="Ana"
                  className="w-full px-3.5 py-2.5 border border-slate-200 rounded-xl text-sm text-slate-800 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-600 focus:border-transparent"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-slate-700 mb-1.5">
                  Apellido
                </label>
                <input
                  name="lastName" type="text" autoComplete="family-name"
                  placeholder="García"
                  className="w-full px-3.5 py-2.5 border border-slate-200 rounded-xl text-sm text-slate-800 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-600 focus:border-transparent"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1.5">
                Email <span className="text-red-500">*</span>
              </label>
              <div className="relative">
                <Mail size={16} strokeWidth={1.5} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  name="email" type="email" required autoComplete="email"
                  placeholder="tu@email.com"
                  className="w-full pl-10 pr-4 py-2.5 border border-slate-200 rounded-xl text-sm text-slate-800 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-600 focus:border-transparent"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1.5">
                Contraseña <span className="text-red-500">*</span>
              </label>
              <div className="relative">
                <Lock size={16} strokeWidth={1.5} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  name="password" type="password" required autoComplete="new-password"
                  placeholder="Mínimo 8 caracteres" minLength={8}
                  className="w-full pl-10 pr-4 py-2.5 border border-slate-200 rounded-xl text-sm text-slate-800 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-600 focus:border-transparent"
                />
              </div>
            </div>
            <button
              type="submit" disabled={isPending}
              className="w-full px-5 py-2.5 bg-blue-600 hover:bg-blue-700 active:scale-[0.98] text-white text-sm font-medium rounded-xl transition-colors disabled:opacity-50"
            >
              {isPending ? "Creando cuenta..." : "Crear cuenta gratuita"}
            </button>
          </form>

          <p className="text-xs text-slate-400 text-center mt-4">
            Al registrarte aceptas nuestros{" "}
            <Link href={`/${locale}/terminos`} className="underline hover:text-slate-600">Términos</Link>
            {" "}y{" "}
            <Link href={`/${locale}/privacidad`} className="underline hover:text-slate-600">Privacidad</Link>.
          </p>
        </div>

        <p className="text-center text-sm text-slate-500 mt-6">
          ¿Ya tienes cuenta?{" "}
          <Link href={`/${locale}/login`} className="font-medium text-blue-600 hover:text-blue-700">
            Inicia sesión
          </Link>
        </p>
      </div>
    </main>
  );
}
