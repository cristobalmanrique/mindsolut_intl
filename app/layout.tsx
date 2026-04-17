// app/layout.tsx
// Layout raíz mínimo — el layout real está en app/[locale]/layout.tsx
export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}