import Link from "next/link";
import {
  Phone, Mail, MapPin, ArrowRight, Globe, Shield, Clock, Award
} from "lucide-react";

const productLinks = [
  { label: "Butt Weld Fittings", href: "/products/butt-weld-fittings" },
  { label: "Flanges", href: "/products/flanges" },
  { label: "Forged Fittings", href: "/products/forged-fittings" },
  { label: "Pipe Nipples", href: "/products/pipe-nipples" },
  { label: "Stub Ends", href: "/products/stub-ends" },
  { label: "Olets / Branch Connections", href: "/products/olets" },
];

const industryLinks = [
  { label: "Oil & Gas", href: "/industries#oil-gas" },
  { label: "Petrochemical", href: "/industries#petrochemical" },
  { label: "Water Treatment", href: "/industries#water-treatment" },
  { label: "Power Generation", href: "/industries#power-generation" },
  { label: "Pharmaceutical", href: "/industries#pharmaceutical" },
];

const companyLinks = [
  { label: "About Us", href: "/about" },
  { label: "Quality Policy", href: "/quality" },
  { label: "Blog / Resources", href: "/blog" },
  { label: "Contact Us", href: "/contact" },
  { label: "Request a Quote", href: "/request-quote" },
  { label: "Admin Portal", href: "/admin/login" },
];

const trustItems = [
  { icon: Shield, label: "ISO 9001 Certified" },
  { icon: Globe, label: "30+ Countries" },
  { icon: Clock, label: "Est. 2007" },
  { icon: Award, label: "15-20 MT/Month" },
];

export default function Footer() {
  const localBusinessJsonLd = {
    "@context": "https://schema.org",
    "@type": "LocalBusiness",
    name: "YOGH INFRA",
    image: "https://www.yoghinfra.com/og-image.jpg",
    "@id": "https://www.yoghinfra.com",
    url: "https://www.yoghinfra.com",
    telephone: "+91-9662679224",
    email: "info@yoghinfra.com",
    address: {
      "@type": "PostalAddress",
      streetAddress: "B-820 Sun West Bank, Opp Rajasthan Hospital",
      addressLocality: "Ahmedabad",
      addressRegion: "Gujarat",
      postalCode: "380013",
      addressCountry: "IN"
    },
    geo: {
      "@type": "GeoCoordinates",
      latitude: 23.0483,
      longitude: 72.5937
    },
    openingHoursSpecification: {
      "@type": "OpeningHoursSpecification",
      dayOfWeek: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"],
      opens: "09:30",
      closes: "18:30"
    }
  };

  return (
    <footer className="bg-pearl text-charcoal">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(localBusinessJsonLd) }}
      />
      {/* Trust Bar */}
      <div className="border-b border-gray-200 bg-steel/30">
        <div className="section-container py-5">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
            {trustItems.map(({ icon: Icon, label }) => (
              <div key={label} className="flex items-center gap-3">
                <div className="w-9 h-9 rounded-xl bg-corporate/20 flex items-center justify-center flex-shrink-0">
                  <Icon size={18} className="text-corporate" />
                </div>
                <span className="text-sm font-semibold text-chrome-dark">{label}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Main Footer Grid */}
      <div className="section-container py-16">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-12">
          {/* Col 1: Company Info */}
          <div className="lg:col-span-1">
            <div className="mb-6 inline-block overflow-hidden">
              <img 
                src="https://res.cloudinary.com/daf6jbmr7/image/upload/v1781776487/b7aba397-a130-4e72-8d82-f02ffef7b51b_ftuxiw.png" 
                alt="YOGH INFRA Logo" 
                className="h-20 w-auto object-contain bg-white/95 p-2 rounded-xl shadow-sm"
                style={{ clipPath: "inset(3%)" }}
              />
            </div>
            <p className="text-chrome-dark text-sm leading-relaxed mb-6">
              Manufacturer of High-Quality Flanges, Pipe Fittings & Industrial Grade Metal Products 
              Serving 30+ countries with ISO-certified quality since 2007.
            </p>
            <div className="space-y-3 text-sm">
              <div className="flex items-start gap-3 text-chrome-dark">
                <MapPin size={15} className="text-corporate flex-shrink-0 mt-0.5" />
                <div>
                  <div className="font-medium text-charcoal text-xs mb-0.5">Office</div>
                  B-820 Sun West Bank, Opp Rajasthan Hospital,<br />
                  Ahmedabad – 380013, Gujarat, India
                </div>
              </div>
              <div className="flex items-start gap-3 text-chrome-dark">
                <MapPin size={15} className="text-corporate flex-shrink-0 mt-0.5" />
                <div>
                  <div className="font-medium text-charcoal text-xs mb-0.5">Factory</div>
                  B-11/B-12 Sumel 6 Industrial Park,<br />
                  Near Hanumanpura BRTS, Ahmedabad
                </div>
              </div>
            </div>
          </div>

          {/* Col 2: Products */}
          <div>
            <h3 className="text-charcoal font-display font-semibold text-sm uppercase tracking-widest mb-5 flex items-center gap-2">
              <span className="w-6 h-0.5 bg-corporate inline-block" />
              Products
            </h3>
            <ul className="space-y-2.5">
              {productLinks.map((link) => (
                <li key={link.href}>
                  <Link
                    href={link.href}
                    className="flex items-center gap-2 text-chrome-dark text-sm hover:text-corporate transition-colors group"
                  >
                    <ArrowRight size={12} className="text-corporate/40 group-hover:text-corporate transition-colors" />
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          {/* Col 3: Industries */}
          <div>
            <h3 className="text-charcoal font-display font-semibold text-sm uppercase tracking-widest mb-5 flex items-center gap-2">
              <span className="w-6 h-0.5 bg-corporate inline-block" />
              Industries
            </h3>
            <ul className="space-y-2.5">
              {industryLinks.map((link) => (
                <li key={link.href}>
                  <Link
                    href={link.href}
                    className="flex items-center gap-2 text-chrome-dark text-sm hover:text-corporate transition-colors group"
                  >
                    <ArrowRight size={12} className="text-corporate/40 group-hover:text-corporate transition-colors" />
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          {/* Col 4: Contact */}
          <div>
            <h3 className="text-charcoal font-display font-semibold text-sm uppercase tracking-widest mb-5 flex items-center gap-2">
              <span className="w-6 h-0.5 bg-corporate inline-block" />
              Contact
            </h3>
            <ul className="space-y-3 mb-6">
              <li>
                <a href="tel:+919662679224" className="flex items-center gap-3 text-chrome-dark text-sm hover:text-corporate transition-colors">
                  <Phone size={14} className="text-corporate flex-shrink-0" />
                  +91 9662679224
                </a>
              </li>
              <li>
                <a href="tel:+919712012040" className="flex items-center gap-3 text-chrome-dark text-sm hover:text-corporate transition-colors">
                  <Phone size={14} className="text-corporate flex-shrink-0" />
                  +91 9712012040
                </a>
              </li>
              <li>
                <a href="mailto:info@yoghinfra.com" className="flex items-center gap-3 text-chrome-dark text-sm hover:text-corporate transition-colors break-all">
                  <Mail size={14} className="text-corporate flex-shrink-0" />
                  info@yoghinfra.com
                </a>
              </li>
            </ul>
            <div className="space-y-2.5">
              {companyLinks.map((link) => (
                <Link key={link.href} href={link.href}
                  className="flex items-center gap-2 text-chrome-dark text-sm hover:text-corporate transition-colors group">
                  <ArrowRight size={12} className="text-corporate/40 group-hover:text-corporate transition-colors" />
                  {link.label}
                </Link>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Bottom Bar */}
      <div className="border-t border-gray-200">
        <div className="section-container py-5 flex flex-col sm:flex-row justify-between items-center gap-3 text-xs text-chrome-dark/60">
          <div>
            © {new Date().getFullYear()} YOGH INFRA. All rights reserved. | 
            Proprietor: <span className="text-chrome-dark/80">YOGH INFRA</span>
          </div>
          <div className="flex items-center gap-1">
            <span>Made with ♥ in</span>
            <span className="text-[#FF9933] font-semibold">India</span>
            <span>🇮🇳</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
