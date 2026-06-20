"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowRight, CheckCircle2, Loader2, PhoneCall } from "lucide-react";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { InquirySchema, type InquiryFormData } from "@/lib/validations";

export default function HomepageCTA() {
  const [status, setStatus] = useState<"idle" | "loading" | "success" | "error">("idle");
  const [errorMsg, setErrorMsg] = useState("");

  const { register, handleSubmit, reset, formState: { errors } } = useForm<InquiryFormData>({
    resolver: zodResolver(InquirySchema) as any,
    defaultValues: { source: "website" },
  });

  const onSubmit = async (data: InquiryFormData) => {
    setStatus("loading");
    setErrorMsg("");
    
    try {
      const response = await fetch("/api/inquiries", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          ...data,
          utm_source: new URLSearchParams(window.location.search).get("utm_source"),
          utm_medium: new URLSearchParams(window.location.search).get("utm_medium"),
          utm_campaign: new URLSearchParams(window.location.search).get("utm_campaign"),
        }),
      });

      const result = await response.json();

      if (response.ok && result.success) {
        setStatus("success");
        reset();
      } else {
        setStatus("error");
        setErrorMsg(result.error ?? "Failed to send inquiry.");
      }
    } catch (err) {
      setStatus("error");
      setErrorMsg("An unexpected error occurred.");
    }
  };

  return (
    <section
      id="inquiry"
      className="py-24 relative overflow-hidden bg-gradient-to-br from-white via-pearl to-gray-100"
    >
      {/* Background Decorators */}
      <div className="absolute top-0 right-0 w-[800px] h-[800px] bg-corporate/5 rounded-full blur-[100px] pointer-events-none" />
      <div className="absolute bottom-0 left-0 w-[600px] h-[600px] bg-blue-100/50 rounded-full blur-[120px] pointer-events-none" />
      <div className="absolute inset-0 hero-grid opacity-50" />

      <div className="relative section-container max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid lg:grid-cols-12 gap-12 lg:gap-20 items-center">
          {/* Left: Copy */}
          <div className="lg:col-span-6">
            <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-corporate/10 text-corporate font-bold text-xs tracking-widest uppercase mb-6 border border-corporate/20 shadow-sm">
              <span className="w-2 h-2 rounded-full bg-corporate animate-pulse" />
              Direct Factory Supply
            </div>
            
            <h2 className="text-4xl md:text-5xl font-display font-black text-charcoal leading-tight mb-6 tracking-tight">
              Ready to Source <br/>
              <span className="text-transparent bg-clip-text bg-gradient-to-r from-corporate to-blue-600">
                Premium SS/Carbon Steel Fittings?
              </span>
            </h2>
            
            <p className="text-gray-600 text-lg leading-relaxed mb-10 font-medium">
              Tell us your exact requirements — product type, material grade, size, quantity, and delivery port. 
              Our engineering and sales team will provide a comprehensive quote within <strong className="text-corporate font-bold bg-corporate/10 px-2 py-0.5 rounded">4 business hours</strong>.
            </p>
            
            <div className="space-y-4 mb-12">
              {[
                "Free material grade selection consultation",
                "Competitive FOB / CIF global pricing",
                "100% Traceable Mill Test Certificates",
                "Third-party inspection support (TUV, DNV, SGS)",
                "Expedited Air & Sea freight worldwide",
              ].map((point) => (
                <div key={point} className="flex items-start gap-4 text-charcoal font-semibold">
                  <div className="w-6 h-6 rounded-full bg-green-100 flex items-center justify-center flex-shrink-0 mt-0.5">
                    <CheckCircle2 size={14} className="text-green-600" />
                  </div>
                  {point}
                </div>
              ))}
            </div>

            <div className="flex flex-col sm:flex-row gap-4">
              <Link href="/request-quote" className="btn-corporate flex items-center justify-center gap-2 px-8 py-4">
                Detailed Quote Form <ArrowRight size={18} />
              </Link>
              <a
                href="https://wa.me/919662679224?text=Hello%2C%20I%20am%20interested%20in%20your%20SS%20pipe%20fittings."
                target="_blank"
                rel="noopener noreferrer"
                className="btn-glass flex items-center justify-center gap-2 px-8 py-4 !bg-white hover:!bg-gray-50 border-gray-200"
              >
                <PhoneCall size={18} className="text-green-500" />
                WhatsApp Direct
              </a>
            </div>
          </div>

          {/* Right: Quick Inquiry Form */}
          <div className="lg:col-span-6 relative">
            {/* Form Highlight Glow */}
            <div className="absolute -inset-1 bg-gradient-to-br from-corporate/20 to-blue-400/20 rounded-3xl blur-xl opacity-70" />
            
            <div className="glass-card bg-white p-8 md:p-10 rounded-3xl border border-gray-100 shadow-[0_20px_50px_rgba(0,0,0,0.05)] relative z-10">
              {status === "success" ? (
                <div className="text-center py-12">
                  <div className="w-20 h-20 rounded-full bg-green-50 flex items-center justify-center mx-auto mb-6">
                    <CheckCircle2 size={40} className="text-green-500" />
                  </div>
                  <h3 className="font-display font-black text-charcoal text-2xl mb-3">Inquiry Sent Successfully!</h3>
                  <p className="text-gray-600 text-base mb-8">
                    Thank you for reaching out. Our engineering team is reviewing your requirements and will respond shortly.
                  </p>
                  <button
                    onClick={() => setStatus("idle")}
                    className="text-corporate font-bold hover:underline"
                  >
                    Submit another requirement
                  </button>
                </div>
              ) : (
                <>
                  <div className="mb-8">
                    <h3 className="font-display font-black text-charcoal text-2xl">
                      Quick Priority Inquiry
                    </h3>
                    <p className="text-sm text-gray-500 mt-2 font-medium">Bypass the queue. Send your specs directly to our sales desk.</p>
                  </div>

                  <form onSubmit={handleSubmit(onSubmit as any)} className="space-y-5">
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                      <div>
                        <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Full Name *</label>
                        <input
                          {...register("full_name")}
                          placeholder="John Doe"
                          className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3"
                        />
                        {errors.full_name && <p className="text-red-500 text-xs mt-1 font-medium">{errors.full_name.message}</p>}
                      </div>
                      <div>
                        <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Company</label>
                        <input
                          {...register("company_name")}
                          placeholder="ACME Corp"
                          className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3"
                        />
                      </div>
                    </div>
                    
                    <div>
                      <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Business Email *</label>
                      <input
                        {...register("email")}
                        type="email"
                        placeholder="john@example.com"
                        className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3"
                      />
                      {errors.email && <p className="text-red-500 text-xs mt-1 font-medium">{errors.email.message}</p>}
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                      <div>
                        <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Phone / WhatsApp</label>
                        <input
                          {...register("mobile")}
                          placeholder="+1 234 567 890"
                          className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3"
                        />
                      </div>
                      <div>
                        <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Country *</label>
                        <input
                          {...register("country")}
                          placeholder="United States"
                          className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3"
                        />
                        {errors.country && <p className="text-red-500 text-xs mt-1 font-medium">{errors.country.message}</p>}
                      </div>
                    </div>

                    <div>
                      <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-1.5">Product Requirements *</label>
                      <textarea
                        {...register("notes")}
                        placeholder="Please detail sizes, grades, quantities, and any specific standards (e.g. ASME B16.9) required."
                        rows={4}
                        className="form-input w-full bg-gray-50 border border-gray-200 text-charcoal placeholder:text-gray-400 focus:bg-white focus:border-corporate focus:ring-2 focus:ring-corporate/20 transition-all rounded-xl px-4 py-3 resize-none"
                      />
                      {errors.notes && <p className="text-red-500 text-xs mt-1 font-medium">{errors.notes.message}</p>}
                    </div>

                    {status === "error" && (
                      <p className="text-red-600 text-sm bg-red-50 border border-red-100 rounded-xl px-4 py-3 font-medium">{errorMsg}</p>
                    )}

                    <button
                      type="submit"
                      disabled={status === "loading"}
                      className="btn-corporate w-full justify-center py-4 rounded-xl text-base shadow-lg hover:shadow-xl transition-all disabled:opacity-70 disabled:cursor-not-allowed mt-2"
                    >
                      {status === "loading" ? (
                        <><Loader2 size={18} className="animate-spin mr-2" /> Processing...</>
                      ) : (
                        <>Submit Requirement <ArrowRight size={18} className="ml-2" /></>
                      )}
                    </button>

                    <p className="text-gray-400 text-[11px] font-medium text-center uppercase tracking-widest mt-4">
                      SSL Secured & Confidential
                    </p>
                  </form>
                </>
              )}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
