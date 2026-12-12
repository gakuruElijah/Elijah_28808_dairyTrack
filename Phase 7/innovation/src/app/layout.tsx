import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "dairyTrack Dairy Analytics",
  description: "Live Oracle Database Demo – Phase VII Innovation",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" style={{ colorScheme: "light" }}>
      <body>{children}</body>
    </html>
  );
}
