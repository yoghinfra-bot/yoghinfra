import { Metadata } from "next";

export const metadata: Metadata = {
  title: "Contact YOGH INFRA | Get Quote | Ahmedabad +91 9662679224",
  description: "Get in touch with YOGH INFRA. Request a quote or reach out for technical inquiries regarding our stainless steel/carbon steel flanges and pipe fittings.",
  alternates: { canonical: "/contact" },
};

export default function ContactLayout({ children }: { children: React.ReactNode }) {
  return <>{children}</>;
}
