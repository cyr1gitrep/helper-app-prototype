import { TRPCProvider } from "@/lib/trpc/Provider";
import type { Metadata } from "next";
import localFont from "next/font/local";
import { PageBackground } from "@/components/layout/PageBackground";
import "./globals.css";

const generalSans = localFont({
  src: [
    {
      path: "./fonts/GeneralSans-Regular.woff2",
      weight: "400",
      style: "normal",
    },
    {
      path: "./fonts/GeneralSans-Semibold.woff2",
      weight: "600",
      style: "normal",
    },
  ],
  variable: "--font-general-sans",
});

export const metadata: Metadata = {
  title: "HELPER — Trusted help. Anytime. Anywhere.",
  description: "Marketplace connecting customers with verified local helpers.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en" className="h-full antialiased">
      <body className={`${generalSans.variable} min-h-full flex flex-col font-sans relative`}>
        <TRPCProvider>
          <PageBackground />
          <main className="flex-1 w-full max-w-[390px] mx-auto pb-24 px-4 pt-6">
            {children}
          </main>
        </TRPCProvider>
      </body>
    </html>
  );
}
