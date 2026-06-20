import React from "react";

interface LogoProps {
  className?: string;
  variant?: "light" | "dark";
}

export function Logo({ className = "", variant = "light" }: LogoProps) {
  const isDark = variant === "dark";
  const textColor = isDark ? "text-white" : "text-charcoal";
  const accentColor = isDark ? "text-blue-400" : "text-corporate";
  
  return (
    <div className={`flex items-center gap-3 ${className}`}>
      {/* Image Mark */}
      <img
        src="https://res.cloudinary.com/daf6jbmr7/image/upload/v1781948872/b7aba397-a130-4e72-8d82-f02ffef7b51b_ftuxiw_m2fuoj.png"
        alt="YOGH INFRA Logo"
        className="w-14 h-14 object-contain shrink-0 group-hover:scale-105 transition-transform duration-500 ease-out"
        style={{ clipPath: "inset(3%)" }}
      />
      
      {/* Wordmark */}
      <div className={`text-[22px] leading-none tracking-tight font-sans uppercase ${textColor}`}>
        <span className="font-black">YOGH</span>
        <span className="font-light ml-1.5 opacity-80">INFRA</span>
      </div>
    </div>
  );
}
