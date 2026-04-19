"use client";
// components/dashboard/DashboardClient.tsx
// Sistema de diseño Mindsolut v1.1
// Header: estructura exacta según UX spec sección 1.2
// Experiencias diferenciadas padre/maestro sobre los mismos componentes — no rutas distintas

import { useState, useTransition } from "react";
import Link from "next/link";
import {
  Download, Camera, Heart, Star,
  BookOpen, LayoutDashboard, ChevronDown,
  LogOut, Settings, ArrowLeftRight
} from "lucide-react";
import { signOut, switchDefaultRole } from "@/lib/auth/actions";
import type { Locale } from "@/lib/i18n/config";

type UserData = {
  id: string;
  first_name: string;
  last_name: string;
  default_role: string;
  roles: string[];
  subscription_tier: string;
  avatar_url: string | null;
};

type Stats = { downloads: number; gradings: number; favorites: number };
type Props = { user: UserData; locale: Locale; stats: Stats };

const tierConfig: Record<string, { label: string; classes: string }> = {
  free:             { label: "Gratuito",     classes: "bg-slate-100 text-slate-600" },
  premium_monthly:  { label: "Premium",      classes: "bg-blue-100 text-blue-800" },
  premium_annual:   { label: "Premium Anual", classes: "bg-blue-100 text-blue-800" },
};

export function DashboardClient({ user, locale, stats }: Props) {
  const [activeRole, setActiveRole] = useState(user.default_role);
  const [menuOpen, setMenuOpen] = useState(false);
  const [isPending, startTransition] = useTransition();

  const hasMultipleRoles =
    user.roles?.includes("parent") && user.roles?.includes("teacher");

  function handleRoleSwitch(role: "parent" | "teacher") {
    if (role === activeRole) return;
    setActiveRole(role);
    startTransition(async () => {
      await switchDefaultRole(role, locale);
    });
  }

  function handleSignOut() {
    startTransition(async () => { await signOut(locale); });
  }

  const tier = tierConfig[user.subscription_tier] || tierConfig.free;
  const firstName = user.first_name || "Usuario";
  const initials = `${user.first_name?.[0] || ""}${user.last_name?.[0] || ""}`.toUpperCase() || "U";

  return (
    <div className="min-h-screen bg-ms-bg">

      {/* ── Header — estructura exacta UX spec 1.2 ─────────────────────── */}
      <header className="bg-white border-b border-slate-200 sticky top-0 z-40">
        <div className="max-w-6xl mx-auto px-4 h-14 flex items-center justify-between gap-4">

          {/* Logo */}
          <Link href={`/${locale}`} className="shrink-0">
            <span className="text-lg font-semibold text-slate-800 tracking-tight">
              mind<span className="text-blue-600">solut</span>
            </span>
          </Link>

          {/* Navegación principal */}
          <nav className="hidden md:flex items-center gap-1">
            {[
              { href: `/${locale}/primaria`, label: "Fichas", icon: <BookOpen size={16} strokeWidth={1.5} /> },
              { href: `/${locale}/ejercicios`, label: "Ejercicios", icon: <Star size={16} strokeWidth={1.5} /> },
              { href: `/${locale}/dashboard`, label: activeRole === "teacher" ? "Mi panel docente" : "Mi espacio", icon: <LayoutDashboard size={16} strokeWidth={1.5} /> },
            ].map(({ href, label, icon }) => (
              <Link
                key={href}
                href={href}
                className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-sm text-slate-600 hover:text-slate-800 hover:bg-slate-50 transition-colors"
              >
                {icon}{label}
              </Link>
            ))}
          </nav>

          {/* Espacio flexible */}
          <div className="flex-1" />

          {/* Bloque de cuenta — UX spec tabla 1.2 */}
          <div className="flex items-center gap-2">
            {/* Badge de plan */}
            <span className={`hidden sm:inline-flex text-xs font-medium px-2 py-0.5 rounded-full ${tier.classes}`}>
              {tier.label}
            </span>

            {/* Selector de rol — solo si tiene ambos */}
            {hasMultipleRoles && (
              <button
                onClick={() => handleRoleSwitch(activeRole === "parent" ? "teacher" : "parent")}
                disabled={isPending}
                className="hidden sm:flex items-center gap-1.5 px-2.5 py-1.5 text-xs text-slate-500 hover:text-slate-700 border border-slate-200 rounded-lg transition-colors disabled:opacity-50"
                title={`Cambiar a modo ${activeRole === "parent" ? "maestro" : "padre"}`}
              >
                <ArrowLeftRight size={12} strokeWidth={1.5} />
                {activeRole === "parent" ? "Padre" : "Maestro"}
              </button>
            )}

            {/* Avatar + menú */}
            <div className="relative">
              <button
                onClick={() => setMenuOpen(!menuOpen)}
                className="flex items-center gap-2 pl-2 pr-1 py-1 rounded-xl hover:bg-slate-50 transition-colors"
              >
                <div className="w-7 h-7 rounded-full bg-blue-600 flex items-center justify-center text-white text-xs font-medium">
                  {user.avatar_url
                    ? <img src={user.avatar_url} alt={firstName} className="w-full h-full rounded-full object-cover" />
                    : initials
                  }
                </div>
                <span className="hidden sm:block text-sm text-slate-700 max-w-[120px] truncate">
                  {firstName}
                </span>
                <ChevronDown size={14} strokeWidth={1.5} className={`text-slate-400 transition-transform ${menuOpen ? "rotate-180" : ""}`} />
              </button>

              {/* Dropdown */}
              {menuOpen && (
                <div className="absolute right-0 top-full mt-1 w-48 bg-white border border-slate-200 rounded-xl shadow-lg py-1 z-50">
                  <div className="px-3 py-2 border-b border-slate-100">
                    <p className="text-xs font-medium text-slate-800 truncate">{firstName} {user.last_name}</p>
                    <p className="text-xs text-slate-400 truncate">{tier.label}</p>
                  </div>
                  <Link
                    href={`/${locale}/perfil`}
                    onClick={() => setMenuOpen(false)}
                    className="flex items-center gap-2.5 px-3 py-2 text-sm text-slate-600 hover:bg-slate-50 transition-colors"
                  >
                    <Settings size={14} strokeWidth={1.5} />
                    Mi perfil
                  </Link>
                  <button
                    onClick={handleSignOut}
                    disabled={isPending}
                    className="w-full flex items-center gap-2.5 px-3 py-2 text-sm text-slate-600 hover:bg-slate-50 transition-colors disabled:opacity-50"
                  >
                    <LogOut size={14} strokeWidth={1.5} />
                    Cerrar sesión
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>
      </header>

      {/* ── Contenido principal ───────────────────────────────────────────── */}
      <main className="max-w-6xl mx-auto px-4 py-8">

        {/* Saludo */}
        <div className="mb-8">
          <h1 className="text-3xl font-medium text-slate-800 leading-tight">
            Hola, {firstName}
          </h1>
          <p className="text-base text-slate-500 mt-1">
            {activeRole === "parent"
              ? "Aquí tienes los recursos para acompañar a tu hijo en casa."
              : "Aquí tienes los recursos para tus clases."}
          </p>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-3 gap-4 mb-8">
          {[
            { label: "Fichas descargadas", value: stats.downloads, icon: <Download size={18} strokeWidth={1.5} /> },
            { label: "Calificaciones IA", value: stats.gradings, icon: <Camera size={18} strokeWidth={1.5} /> },
            { label: "Favoritos", value: stats.favorites, icon: <Heart size={18} strokeWidth={1.5} /> },
          ].map(({ label, value, icon }) => (
            <div key={label} className="bg-white border border-slate-200 rounded-xl p-4">
              <div className="text-blue-600 mb-2">{icon}</div>
              <div className="text-2xl font-medium text-slate-800">{value}</div>
              <div className="text-xs text-slate-500 mt-0.5">{label}</div>
            </div>
          ))}
        </div>

        {/* Contenido diferenciado — mismo componente, distintos textos y énfasis */}
        {activeRole === "parent"
          ? <ParentView locale={locale} tier={user.subscription_tier} />
          : <TeacherView locale={locale} tier={user.subscription_tier} />
        }
      </main>
    </div>
  );
}

// ── Vista Padre ───────────────────────────────────────────────────────────────
function ParentView({ locale, tier }: { locale: Locale; tier: string }) {
  return (
    <div>
      <h2 className="text-lg font-medium text-slate-800 mb-4">¿Qué quieres hacer hoy?</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <ActionCard href={`/${locale}/primaria`} icon={<BookOpen size={20} strokeWidth={1.5} />} title="Buscar fichas por grado" description="Encuentra fichas para el grado de tu hijo" />
        <ActionCard href={`/${locale}/calificacion`} icon={<Camera size={20} strokeWidth={1.5} />} title="Calificar ficha resuelta" description="Sube una foto y recibe corrección automática" badge={tier === "free" ? "1/mes" : undefined} />
        <ActionCard href={`/${locale}/favoritos`} icon={<Heart size={20} strokeWidth={1.5} />} title="Mis fichas guardadas" description="Fichas organizadas en colecciones" />
        {tier === "free" && (
          <ActionCard href={`/${locale}/suscripcion`} icon={<Star size={20} strokeWidth={1.5} />} title="Ver planes Premium" description="Descargas ilimitadas y calificación IA sin límite" highlight />
        )}
      </div>
    </div>
  );
}

// ── Vista Maestro ─────────────────────────────────────────────────────────────
function TeacherView({ locale, tier }: { locale: Locale; tier: string }) {
  return (
    <div>
      <h2 className="text-lg font-medium text-slate-800 mb-4">Recursos para tus clases</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <ActionCard href={`/${locale}/primaria`} icon={<BookOpen size={20} strokeWidth={1.5} />} title="Recursos por currículo" description="Fichas alineadas a competencias y criterios de evaluación" />
        <ActionCard href={`/${locale}/calificacion`} icon={<Camera size={20} strokeWidth={1.5} />} title="Calificación automática" description="Corrige fichas de tus alumnos con IA" badge={tier === "free" ? "1/mes" : undefined} />
        <ActionCard href={`/${locale}/favoritos`} icon={<Heart size={20} strokeWidth={1.5} />} title="Mis colecciones" description="Organiza recursos por unidad o grupo de clase" />
        {tier === "free" && (
          <ActionCard href={`/${locale}/suscripcion`} icon={<Star size={20} strokeWidth={1.5} />} title="Ver planes Premium" description="Acceso completo al catálogo y calificación IA ilimitada" highlight />
        )}
      </div>
    </div>
  );
}

// ── Tarjeta de acción ─────────────────────────────────────────────────────────
function ActionCard({
  href, icon, title, description, badge, highlight = false,
}: {
  href: string;
  icon: React.ReactNode;
  title: string;
  description: string;
  badge?: string;
  highlight?: boolean;
}) {
  return (
    <Link
      href={href}
      className={`relative flex items-start gap-3.5 p-4 rounded-xl border transition-shadow hover:shadow-sm ${
        highlight
          ? "border-blue-200 bg-blue-50 hover:bg-blue-50"
          : "border-slate-200 bg-white"
      }`}
    >
      <div className={`shrink-0 w-9 h-9 rounded-lg flex items-center justify-center ${
        highlight ? "bg-blue-600 text-white" : "bg-slate-100 text-slate-500"
      }`}>
        {icon}
      </div>
      <div className="flex-1 min-w-0">
        <div className={`text-sm font-medium ${highlight ? "text-blue-800" : "text-slate-800"}`}>
          {title}
        </div>
        <div className="text-xs text-slate-500 mt-0.5 leading-relaxed">{description}</div>
      </div>
      {badge && (
        <span className="absolute top-3 right-3 text-xs bg-slate-100 text-slate-500 px-1.5 py-0.5 rounded-full">
          {badge}
        </span>
      )}
    </Link>
  );
}
