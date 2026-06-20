"use client";

import Link from "next/link";
import { Settings, ShieldCheck, Globe, MoveRight, Award, ChevronDown } from "lucide-react";
import { motion } from "framer-motion";

export default function HeroSection() {
  const containerVariants = {
    hidden: { opacity: 0 },
    show: {
      opacity: 1,
      transition: {
        staggerChildren: 0.2,
        delayChildren: 0.3,
      }
    }
  };

  const itemVariants = {
    hidden: { y: 30, opacity: 0 },
    show: { 
      y: 0, 
      opacity: 1, 
      transition: { type: "spring" as const, bounce: 0.4, duration: 1 } 
    }
  };

  return (
    <section className="relative min-h-screen flex flex-col justify-center overflow-hidden">
      
      {/* Full Bleed Cinematic Video Background */}
      <div className="absolute inset-0 w-full h-full">
        <video 
          autoPlay 
          loop 
          muted 
          playsInline 
          className="w-full h-full object-cover scale-105"
        >
          <source src="https://res.cloudinary.com/doudwrrwz/video/upload/q_auto/f_auto/v1779627821/Cinematic_documentary_style_vi_uagb9t.mp4" type="video/mp4" />
        </video>
        
        {/* Cinematic Overlays for Readability */}
        <div className="absolute inset-0 bg-charcoal/40 mix-blend-multiply" />
        <div className="absolute inset-0 bg-gradient-to-b from-charcoal/70 via-corporate-dark/30 to-charcoal/90" />
        <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,transparent_0%,rgba(2,6,23,0.6)_100%)]" />
      </div>

      {/* Main Content Centered */}
      <div className="relative z-10 w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center pt-24 pb-32">
        <motion.div 
          variants={containerVariants}
          initial="hidden"
          animate="show"
          className="flex flex-col items-center max-w-4xl mx-auto"
        >
          <motion.div variants={itemVariants} className="inline-flex items-center gap-2.5 px-5 py-2 rounded-full bg-white/5 backdrop-blur-xl border border-white/20 text-white font-bold text-xs tracking-[0.2em] uppercase mb-10 shadow-2xl">
            <span className="w-2 h-2 rounded-full bg-blue-400 animate-pulse shadow-[0_0_12px_rgba(96,165,250,0.8)]" />
            Global Infrastructure Manufacturing
          </motion.div>
          
          <motion.h1 variants={itemVariants} className="text-5xl md:text-7xl lg:text-[5.5rem] font-sans font-medium text-white leading-[1.05] tracking-tighter mb-8 shadow-black/20 drop-shadow-xl">
            Engineered for <br/>
            <span className="font-black text-transparent bg-clip-text bg-gradient-to-r from-blue-400 via-corporate-light to-white">
              Extreme Integrity
            </span>
          </motion.h1>
          
          <motion.p variants={itemVariants} className="text-lg md:text-xl text-gray-300 max-w-2xl mb-14 leading-relaxed font-medium">
            State-of-the-art manufacturing of high-performance Stainless Steel and Carbon Steel pipe fittings, flanges, and forged components for the world's most critical industries.
          </motion.p>
          
          <motion.div variants={itemVariants} className="flex flex-col sm:flex-row gap-6">
            <Link href="/request-quote" className="group relative inline-flex items-center justify-center px-8 py-4 text-sm font-bold text-white bg-gradient-to-b from-corporate-light to-corporate rounded-full overflow-hidden shadow-[0_8px_20px_rgba(0,86,210,0.4)] transition-all hover:-translate-y-1 hover:shadow-[0_12px_25px_rgba(0,86,210,0.6)] ring-1 ring-white/20">
              <div className="absolute inset-0 w-full h-full bg-gradient-to-r from-corporate to-corporate-dark opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
              <span className="relative flex items-center tracking-wide uppercase">
                Request Instant Quote
                <MoveRight size={18} className="ml-3 group-hover:translate-x-1.5 transition-transform duration-300" />
              </span>
            </Link>
            <Link href="/products" className="group relative inline-flex items-center justify-center px-8 py-4 text-sm font-bold text-white bg-white/5 backdrop-blur-lg border border-white/20 rounded-full overflow-hidden transition-all hover:bg-white/15 hover:-translate-y-1 ring-1 ring-transparent hover:ring-white/30">
              <span className="relative tracking-wide uppercase">
                Explore Catalog
              </span>
            </Link>
          </motion.div>
        </motion.div>
      </div>

      {/* Floating Trust Bar at Bottom */}
      <div className="absolute bottom-0 left-0 w-full z-20 bg-gradient-to-t from-charcoal to-transparent pt-12 pb-6">
        <motion.div 
          initial={{ opacity: 0, y: 50 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 1.2, duration: 0.8 }}
          className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8"
        >
          <div className="glass-card bg-white/5 backdrop-blur-xl border border-white/10 rounded-2xl p-6 md:p-8 grid grid-cols-2 md:grid-cols-4 gap-8 md:gap-4 divide-y md:divide-y-0 md:divide-x divide-white/10 shadow-2xl">
            
            <div className="flex items-center justify-center gap-5 pt-4 md:pt-0">
              <div className="w-14 h-14 rounded-full bg-blue-500/10 border border-blue-400/20 flex items-center justify-center group hover:bg-blue-500/20 transition-colors">
                <Globe className="text-blue-400 group-hover:scale-110 transition-transform" strokeWidth={1.5} size={28} />
              </div>
              <div className="text-left">
                <div className="text-3xl font-sans font-black text-white tracking-tight">25+</div>
                <div className="text-[11px] font-bold text-blue-200/70 uppercase tracking-widest mt-0.5">Countries Exported</div>
              </div>
            </div>

            <div className="flex items-center justify-center gap-5 pt-4 md:pt-0">
              <div className="w-14 h-14 rounded-full bg-blue-500/10 border border-blue-400/20 flex items-center justify-center group hover:bg-blue-500/20 transition-colors">
                <ShieldCheck className="text-blue-400 group-hover:scale-110 transition-transform" strokeWidth={1.5} size={28} />
              </div>
              <div className="text-left">
                <div className="text-3xl font-sans font-black text-white tracking-tight">ISO 9001</div>
                <div className="text-[11px] font-bold text-blue-200/70 uppercase tracking-widest mt-0.5">Certified Quality</div>
              </div>
            </div>

            <div className="flex items-center justify-center gap-5 pt-4 md:pt-0">
              <div className="w-14 h-14 rounded-full bg-blue-500/10 border border-blue-400/20 flex items-center justify-center group hover:bg-blue-500/20 transition-colors">
                <Settings className="text-blue-400 group-hover:scale-110 transition-transform" strokeWidth={1.5} size={28} />
              </div>
              <div className="text-left">
                <div className="text-3xl font-sans font-black text-white tracking-tight">ASME</div>
                <div className="text-[11px] font-bold text-blue-200/70 uppercase tracking-widest mt-0.5">ASTM & DIN Standards</div>
              </div>
            </div>

            <div className="flex items-center justify-center gap-5 pt-4 md:pt-0">
              <div className="w-14 h-14 rounded-full bg-blue-500/10 border border-blue-400/20 flex items-center justify-center group hover:bg-blue-500/20 transition-colors">
                <Award className="text-blue-400 group-hover:scale-110 transition-transform" strokeWidth={1.5} size={28} />
              </div>
              <div className="text-left">
                <div className="text-3xl font-sans font-black text-white tracking-tight">15-20</div>
                <div className="text-[11px] font-bold text-blue-200/70 uppercase tracking-widest mt-0.5">MT / Month Capacity</div>
              </div>
            </div>

          </div>
        </motion.div>
      </div>

      {/* Scroll indicator */}
      <motion.div 
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ delay: 2, duration: 1 }}
        className="absolute bottom-36 left-1/2 -translate-x-1/2 z-10 flex flex-col items-center gap-3"
      >
        <div className="w-6 h-10 border-2 border-white/30 rounded-full flex justify-center p-1">
          <motion.div 
            animate={{ y: [0, 12, 0], opacity: [1, 0, 1] }}
            transition={{ repeat: Infinity, duration: 1.5, ease: "easeInOut" }}
            className="w-1.5 h-1.5 bg-white rounded-full"
          />
        </div>
        <ChevronDown size={16} className="text-white/50 -mt-2 animate-bounce" />
      </motion.div>

    </section>
  );
}
