"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import { Menu, X, ChevronDown, MoveRight } from "lucide-react";
import { motion, AnimatePresence } from "framer-motion";
import { Logo } from "@/components/ui/Logo";

export default function Navbar() {
  const [isScrolled, setIsScrolled] = useState(false);
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [activeDropdown, setActiveDropdown] = useState<string | null>(null);

  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);
    };
    window.addEventListener("scroll", handleScroll);
    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  const navLinks = [
    { name: "Home", href: "/" },
    { name: "Products", href: "/products", hasDropdown: true },
    { name: "Materials", href: "/materials" },
    { name: "Industries", href: "/industries" },
    { name: "Blog", href: "/blog" },
    { name: "About", href: "/about" },
    { name: "Contact", href: "/contact" },
  ];

  const productCategories = [
    { title: "Butt Weld Fittings", desc: "Seamless & welded SS/Carbon...", tag: "SS/Carbon Steel" },
    { title: "Flanges", desc: "High-integrity flanges (Weld Nec...", tag: "SS/Carbon Steel" },
    { title: "SS/Carbon Steel Flanges", desc: "Premium stainless steel/carbon...", tag: "SS/Carbon Steel" },
    { title: "Forged Fittings", desc: "High-pressure socket weld and...", tag: "SS/Carbon Steel" },
    { title: "Pipe Nipples", desc: "Close, short, and long nipples...", tag: "SS/Carbon Steel" },
    { title: "Stub Ends", desc: "MSS SP-43 Type A & B stub end...", tag: "SS/Carbon Steel" },
    { title: "Branch Connections (Olets)", desc: "Weldolets, Threadolets, and...", tag: "SS/Carbon Steel" },
    { title: "Pipes & Tubes", desc: "Seamless and welded stainless...", tag: "SS/Carbon Steel" },
    { title: "Industrial Valves", desc: "Gate, globe, check, and ball valv...", tag: "SS/Carbon Steel" },
    { title: "Industrial Fasteners", desc: "High-strength stainless...", tag: "SS/Carbon Steel" },
    { title: "Dairy Fittings", desc: "Sanitary stainless steel/carbon...", tag: "SS/Carbon Steel" },
    { title: "Instrumentation Fittings", desc: "Precision double ferrule tube...", tag: "SS/Carbon Steel" },
    { title: "Sheets, Plates & Coils", desc: "High-quality stainless steel/carb...", tag: "SS/Carbon Steel" },
  ];

  return (
    <>
      <motion.nav
        initial={{ y: -100 }}
        animate={{ y: 0 }}
        transition={{ duration: 0.6, ease: [0.22, 1, 0.36, 1] }}
        className={`fixed w-full z-50 transition-all duration-500 bg-white shadow-sm border-b border-gray-200 ${
          isScrolled ? "py-2 lg:py-3" : "py-3 lg:py-4"
        }`}
      >
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between items-center">
            
            {/* Brand Logo */}
            <Link href="/" className="flex items-center group overflow-hidden py-1">
              <Logo variant="light" />
            </Link>

            {/* Desktop Navigation */}
            <div className="hidden lg:flex items-center gap-6 xl:gap-8">
              <div className="flex items-center gap-6 xl:gap-8 px-4 py-2 relative">
                {navLinks.map((link) => (
                  <div 
                    key={link.name}
                    className="relative group h-full py-4"
                    onMouseEnter={() => link.hasDropdown && setActiveDropdown(link.name)}
                    onMouseLeave={() => link.hasDropdown && setActiveDropdown(null)}
                  >
                    <Link 
                      href={link.href}
                      className={`flex items-center gap-1 text-sm font-bold transition-colors duration-300 relative ${
                        activeDropdown === link.name ? 'text-corporate' : 'text-charcoal group-hover:text-corporate'
                      }`}
                    >
                      {link.name}
                      {link.hasDropdown && <ChevronDown size={14} className={`transition-transform duration-300 ${activeDropdown === link.name ? 'rotate-180' : ''}`} />}
                      <span className={`absolute -bottom-1 left-0 h-[2px] bg-corporate transition-all duration-300 rounded-full ${
                        activeDropdown === link.name ? 'w-full' : 'w-0 group-hover:w-full'
                      }`}></span>
                    </Link>

                    {/* Mega Menu Dropdown */}
                    {link.hasDropdown && (
                      <AnimatePresence>
                        {activeDropdown === link.name && (
                          <motion.div
                            initial={{ opacity: 0, y: 10 }}
                            animate={{ opacity: 1, y: 0 }}
                            exit={{ opacity: 0, y: 10 }}
                            transition={{ duration: 0.2 }}
                            className="absolute top-[100%] left-1/2 -translate-x-1/2 w-[800px] bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden"
                          >
                            <div className="p-8">
                              <div className="grid grid-cols-2 gap-x-8 gap-y-6">
                                {productCategories.map((cat, idx) => (
                                  <Link href={`/products#${cat.title.toLowerCase().replace(/[\s&]+/g, '-')}`} key={idx} className="group/item flex items-start gap-4">
                                    <div className="flex-shrink-0 mt-1">
                                      <span className="text-[10px] font-bold px-2 py-1 bg-gray-100 text-charcoal rounded-md whitespace-nowrap">
                                        {cat.tag}
                                      </span>
                                    </div>
                                    <div>
                                      <h4 className="text-sm font-bold text-charcoal group-hover/item:text-corporate transition-colors">
                                        {cat.title}
                                      </h4>
                                      <p className="text-xs text-gray-500 mt-1">
                                        {cat.desc}
                                      </p>
                                    </div>
                                  </Link>
                                ))}
                              </div>
                            </div>
                            
                            <div className="bg-gray-50 p-4 text-center border-t border-gray-100">
                              <Link href="/products" className="inline-flex items-center justify-center text-sm font-bold text-corporate hover:text-corporate-dark transition-colors">
                                View Full Catalog
                                <MoveRight size={16} className="ml-2" />
                              </Link>
                            </div>
                          </motion.div>
                        )}
                      </AnimatePresence>
                    )}
                  </div>
                ))}
              </div>
            </div>

            {/* Mobile Menu Toggle */}
            <button 
              className="lg:hidden p-2 text-charcoal hover:text-corporate transition-colors"
              onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
            >
              {isMobileMenuOpen ? <X size={28} /> : <Menu size={28} />}
            </button>
          </div>
        </div>
      </motion.nav>

      {/* Mobile Menu Overlay */}
      <AnimatePresence>
        {isMobileMenuOpen && (
          <motion.div 
            initial={{ opacity: 0, backdropFilter: "blur(0px)" }}
            animate={{ opacity: 1, backdropFilter: "blur(20px)" }}
            exit={{ opacity: 0, backdropFilter: "blur(0px)" }}
            className="fixed inset-0 z-40 bg-white/95 lg:hidden pt-24 overflow-y-auto"
          >
            <div className="flex flex-col items-center gap-8 p-8 min-h-screen">
              {navLinks.map((link, i) => (
                <motion.div
                  key={link.name}
                  initial={{ opacity: 0, y: 20 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: i * 0.1 }}
                >
                  <Link 
                    href={link.href}
                    onClick={() => setIsMobileMenuOpen(false)}
                    className="text-2xl font-display font-bold text-charcoal hover:text-corporate"
                  >
                    {link.name}
                  </Link>
                </motion.div>
              ))}
              <motion.div
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.5 }}
                className="w-full mt-4"
              >
                <Link 
                  href="/request-quote"
                  onClick={() => setIsMobileMenuOpen(false)}
                  className="btn-corporate w-full flex justify-center text-lg py-4"
                >
                  Request Quote
                </Link>
              </motion.div>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
}
