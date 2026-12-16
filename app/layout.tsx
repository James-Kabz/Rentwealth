import type { Metadata } from "next";
import "./globals.css";
import "./pilot.css";

export const metadata: Metadata = {
  title: "RentWealth | Cashless rent collections",
  description: "A working demo for flexible, cashless rent payments.",
  icons: { icon: "/icon.svg" },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
