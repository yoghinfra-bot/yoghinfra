"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowRight, ImageOff } from "lucide-react";
import type { Product } from "@/types";
import { categoryLabel } from "@/lib/utils";

interface Props {
  products: Partial<Product>[];
}

// Client component to handle image fallback
function ProductImage({ src, alt, category }: { src?: string | null, alt: string, category: string }) {
  const [error, setError] = useState(false);

  if (!src || error) {
    return (
      <div className="flex flex-col items-center justify-center h-full w-full opacity-40 bg-gray-50">
        <div className="w-16 h-16 rounded-full border-2 border-charcoal/20 flex items-center justify-center mb-2">
          <ImageOff className="text-charcoal/40" size={24} />
        </div>
        <span className="text-xs text-charcoal/60 font-medium text-center px-4">
          {categoryLabel(category)} Image Unavailable
        </span>
      </div>
    );
  }

  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={src}
      alt={alt}
      onError={() => setError(true)}
      className="w-full h-full object-contain mix-blend-multiply p-4 group-hover:scale-105 transition-transform duration-500"
    />
  );
}

export default function FeaturedProducts({ products }: Props) {
  if (!products.length) return null;

  return (
    <section className="py-24 bg-white">
      <div className="section-container">
        <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-6 mb-14">
          <div>
            <div className="section-tag">
              <span className="w-8 h-0.5 bg-corporate" />
              Featured Products
            </div>
            <h2 className="section-heading">
              Top-Selling{" "}
              <span className="text-gradient-corporate">SS/Carbon Steel Products</span>
            </h2>
          </div>
          <Link href="/products" className="btn-glass flex-shrink-0 text-sm">
            All Products <ArrowRight size={15} />
          </Link>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 stagger">
          {products.map((product) => (
            <Link
              key={product.id}
              href={`/products/${product.category}/${product.slug}`}
              className="product-card group"
            >
              {/* Image Container */}
              <div className="relative h-52 bg-gradient-to-br from-corporate/5 to-industrial/5 flex items-center justify-center overflow-hidden">
                <ProductImage 
                  src={product.primary_image_url} 
                  alt={product.name || "Product"} 
                  category={product.category || ""} 
                />
                
                {/* Category badge */}
                <div className="absolute top-3 left-3">
                  <span className="standard-badge text-[10px]">
                    {categoryLabel(product.category ?? "")}
                  </span>
                </div>
              </div>

              <div className="p-5">
                <h3 className="font-display font-bold text-charcoal text-base mb-2 group-hover:text-corporate transition-colors line-clamp-1">
                  {product.name}
                </h3>
                {product.short_description && (
                  <p className="text-gray-500 text-xs leading-relaxed mb-3 line-clamp-2">
                    {product.short_description}
                  </p>
                )}
                <div className="flex items-center gap-2 text-corporate text-sm font-semibold">
                  Get Quote <ArrowRight size={13} className="group-hover:translate-x-1 transition-transform" />
                </div>
              </div>
            </Link>
          ))}
        </div>
      </div>
    </section>
  );
}
