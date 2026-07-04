"use client";

import React, { useState, useEffect } from "react";
import Image from "next/image";

const banners = [
  "/banners/banner1.jpg",
  "/banners/banner2.jpg",
  "/banners/banner3.jpg",
  "/banners/banner4.jpg",
];

export function BannerCarousel() {
  const [currentIndex, setCurrentIndex] = useState(0);

  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentIndex((prevIndex) => (prevIndex + 1) % banners.length);
    }, 4000); // 4 seconds per banner
    return () => clearInterval(timer);
  }, []);

  return (
    <section className="mb-8 w-full">
      <div className="relative w-full h-[180px] sm:h-[220px] rounded-2xl overflow-hidden shadow-sm bg-slate-100">
        <Image
          src={banners[currentIndex]}
          alt={`Advertisement Banner ${currentIndex + 1}`}
          fill
          className="object-cover transition-opacity duration-500"
          priority
        />
        
        {/* Pagination Dots */}
        <div className="absolute bottom-3 left-0 right-0 flex justify-center gap-1.5 z-10">
          {banners.map((_, index) => (
            <button
              key={index}
              onClick={() => setCurrentIndex(index)}
              className={`w-1.5 h-1.5 rounded-full transition-all duration-300 ${
                currentIndex === index
                  ? "bg-white w-3"
                  : "bg-white/50 hover:bg-white/80"
              }`}
              aria-label={`Go to slide ${index + 1}`}
            />
          ))}
        </div>
      </div>
    </section>
  );
}
