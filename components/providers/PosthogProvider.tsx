"use client";
// components/providers/PosthogProvider.tsx
// Inicializa Posthog una sola vez al cargar la app
// Solo se activa en producción para no contaminar analytics con datos de desarrollo

import posthog from "posthog-js";
import { PostHogProvider } from "posthog-js/react";
import { useEffect } from "react";

export function PosthogProvider({ children }: { children: React.ReactNode }) {
  useEffect(() => {
    // Solo inicializar en producción
    if (
      process.env.NEXT_PUBLIC_POSTHOG_KEY &&
      process.env.NODE_ENV === "production"
    ) {
      posthog.init(process.env.NEXT_PUBLIC_POSTHOG_KEY, {
        api_host: process.env.NEXT_PUBLIC_POSTHOG_HOST ?? "https://eu.i.posthog.com",
        person_profiles: "identified_only",
        capture_pageview: false, // Manejamos pageviews manualmente con el router
        capture_pageleave: true,
      });
    }
  }, []);

  return <PostHogProvider client={posthog}>{children}</PostHogProvider>;
}
