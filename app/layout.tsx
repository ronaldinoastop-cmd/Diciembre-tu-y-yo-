import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Diciembre, tú y yo",
  description: "31 días. Dos historias. Un diciembre para recordar.",
  applicationName: "Diciembre, tú y yo",
  manifest: "/manifest.webmanifest",
};
export const viewport: Viewport = {
  themeColor: "#35121f",
  width: "device-width",
  initialScale: 1,
};
export default function RootLayout({ children }: Readonly<{children: React.ReactNode}>) {
  return <html lang="es"><body>{children}</body></html>;
}
