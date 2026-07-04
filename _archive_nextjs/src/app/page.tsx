"use client";

import React, { useState } from "react";
import Image from "next/image";
import { GlassCard } from "@/components/glass/GlassCard";
import { GlassNav } from "@/components/glass/GlassNav";
import { BannerCarousel } from "@/components/ui/BannerCarousel";

// Mock helper data matching the category schema and rating/hourlyRate attributes
const HELPERS_DATA = [
  {
    id: "h1",
    name: "Michael Tan",
    avatar: "/avatars/cyrone.jpg",
    rating: 4.9,
    completedJobs: 142,
    hourlyRate: 350,
    categories: ["Cleaning", "Repairs"],
    isAvailable: true,
    barangay: "Poblacion",
    city: "Makati",
  },
  {
    id: "h2",
    name: "Patricia Reyes",
    avatar: "/avatars/mariz.jpg",
    rating: 4.8,
    completedJobs: 98,
    hourlyRate: 300,
    categories: ["Cleaning", "Pet Care"],
    isAvailable: true,
    barangay: "Bel-Air",
    city: "Makati",
  },
  {
    id: "h3",
    name: "Gabriel Mendoza",
    avatar: "/avatars/juan.jpg",
    rating: 4.7,
    completedJobs: 64,
    hourlyRate: 400,
    categories: ["Repairs", "Electrical", "Plumbing"],
    isAvailable: true,
    barangay: "San Lorenzo",
    city: "Makati",
  },
  {
    id: "h4",
    name: "Sofia Castro",
    avatar: "/avatars/ana.jpg",
    rating: 4.9,
    completedJobs: 110,
    hourlyRate: 300,
    categories: ["Gardening", "Pet Care"],
    isAvailable: false,
    barangay: "Guadalupe Nuevo",
    city: "Makati",
  },
];

const CATEGORIES = [
  { name: "Cleaning", iconPath: "M19 7h-1V6a3 3 0 0 0-3-3H9a3 3 0 0 0-3 3v1H5a3 3 0 0 0-3 3v8a3 3 0 0 0 3 3h14a3 3 0 0 0 3-3v-8a3 3 0 0 0-3-3ZM8 6a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v1H8V6Zm12 12a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1v-8a1 1 0 0 1 1-1h14a1 1 0 0 1 1 1v8Z" },
  { name: "Plumbing", iconPath: "M19.43 12.98A7.79 7.79 0 0 0 20 9.5a8 8 0 0 0-16 0c0 1.22.28 2.37.78 3.4L3 17.5a1 1 0 0 0 1 1h4a1 1 0 0 0 1-1v-1.12c.57-.23 1.1-.55 1.57-.95l3.87 3.87a1 1 0 0 0 1.42 0l3.87-3.87a1 1 0 0 0 0-1.42l-1.3-1.03ZM12 3.5a6 6 0 0 1 6 6 5.82 5.82 0 0 1-.36 2h-1.9A4.1 4.1 0 0 0 16 11H8v-1.5a4 4 0 0 0-4-4v-.5a6 6 0 0 1 12 0ZM5 16.5v-1h3v1H5Z" },
  { name: "Repairs", iconPath: "M22.7 19l-9.1-9.1c.9-2.3.4-5-1.5-6.9-2-2-5-2.4-7.4-1.3L9 6.2 6.2 9 1.7 4.5C.6 6.9 1 9.9 3 11.9c1.9 1.9 4.6 2.4 6.9 1.5l9.1 9.1c.4.4 1 .4 1.4 0l2.3-2.3c.4-.4.4-1.1 0-1.5z" },
  { name: "Gardening", iconPath: "M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 17.93c-3.95-.49-7-3.85-7-7.93 0-.62.08-1.21.21-1.79L9 13v1c0 1.1.9 2 2 2v1.93zm6.9-2.54c-.26-.81-1-1.39-1.9-1.39h-1v-3c0-.55-.45-1-1-1H8v-2h2c.55 0 1-.45 1-1V7h2c1.1 0 2-.9 2-2v-.41c2.93 1.19 5 4.06 5 7.41 0 1.84-.63 3.54-1.7 4.93z" },
  { name: "Pet Care", iconPath: "M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" },
  { name: "Electrical", iconPath: "M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z" }
];

export default function Home() {
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null);
  const [searchQuery, setSearchQuery] = useState("");

  const filteredHelpers = HELPERS_DATA.filter((helper) => {
    const matchesCategory = selectedCategory 
      ? helper.categories.includes(selectedCategory) 
      : true;
    const matchesSearch = helper.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      helper.barangay.toLowerCase().includes(searchQuery.toLowerCase()) ||
      helper.categories.some(cat => cat.toLowerCase().includes(searchQuery.toLowerCase()));
    return matchesCategory && matchesSearch;
  });

  return (
    <div className="flex flex-col min-h-screen">
      {/* Header section with title & notification/profile */}
      <header className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-xl font-bold text-brand-navy font-display">Dashboard</h1>
        </div>
        <div className="flex items-center gap-3">
          <button className="w-10 h-10 rounded-full flex items-center justify-center bg-white/60 border border-white/50 shadow-sm backdrop-blur-md relative">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5 text-brand-navy">
              <path strokeLinecap="round" strokeLinejoin="round" d="M14.857 17.082a23.848 23.848 0 005.454-1.31A8.967 8.967 0 0118 9.75v-.7V9A6 6 0 006 9v.75a8.967 8.967 0 01-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 01-5.714 0m5.714 0a3 3 0 11-5.714 0" />
            </svg>
            <span className="absolute top-2 right-2 w-2 h-2 rounded-full bg-red-500"></span>
          </button>
          <div className="w-10 h-10 rounded-full border-2 border-white overflow-hidden shadow-sm relative">
            <Image 
              src="/avatars/user.jpg" 
              alt="User Profile" 
              width={40} 
              height={40}
              className="object-cover"
            />
          </div>
        </div>
      </header>

      {/* Advertisement Banner Carousel */}
      <BannerCarousel />

      {/* Hero Welcome banner */}
      <section className="mb-6">
        <h1 className="text-2xl font-bold tracking-tight text-brand-navy font-display mb-1">
          Find trusted help
        </h1>
        <p className="text-sm text-slate-500">
          Anytime. Anywhere.
        </p>
      </section>

      {/* Elegant glassmorphic search input */}
      <div className="relative mb-6">
        <div className="absolute inset-y-0 left-4 flex items-center pointer-events-none">
          <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={2} stroke="currentColor" className="w-4 h-4 text-slate-400">
            <path strokeLinecap="round" strokeLinejoin="round" d="M21 21l-5.197-5.197m0 0A7.5 7.5 0 105.196 5.196a7.5 7.5 0 0010.607 10.607z" />
          </svg>
        </div>
        <input 
          type="text" 
          placeholder="Search services, names, barangays..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          className="w-full h-12 pl-11 pr-4 rounded-xl border border-white/60 bg-white/45 backdrop-blur-[16px] text-sm text-brand-navy placeholder-slate-400 outline-none focus:border-brand-skyBlue/50 transition-all shadow-sm"
        />
      </div>

      {/* Horizontal scrolling Categories Picker */}
      <section className="mb-8">
        <div className="flex items-center justify-between mb-3">
          <h2 className="text-sm font-semibold tracking-tight text-brand-navy">Categories</h2>
          {selectedCategory && (
            <button 
              onClick={() => setSelectedCategory(null)}
              className="text-xs text-brand-skyBlue font-medium"
            >
              Clear filter
            </button>
          )}
        </div>
        <div className="flex gap-4 overflow-x-auto no-scrollbar py-2 -mx-4 px-4">
          {CATEGORIES.map((cat) => {
            const isSelected = selectedCategory === cat.name;
            return (
              <button 
                key={cat.name} 
                onClick={() => setSelectedCategory(isSelected ? null : cat.name)}
                className="flex flex-col items-center gap-1.5 shrink-0 transition-transform active:scale-95"
              >
                <div 
                  className={`
                    w-14 h-14 rounded-full flex items-center justify-center border transition-all duration-300
                    ${isSelected 
                      ? "bg-gradient-to-tr from-[#0099FF] to-[#00CC99] border-transparent text-white shadow-md shadow-brand-skyBlue/20" 
                      : "bg-white/50 border-white/50 text-brand-navy backdrop-blur-md hover:bg-white/70"
                    }
                  `}
                >
                  <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5">
                    <path strokeLinecap="round" strokeLinejoin="round" d={cat.iconPath} />
                  </svg>
                </div>
                <span className={`text-[11px] font-medium transition-colors ${isSelected ? "text-brand-skyBlue font-semibold" : "text-slate-500"}`}>
                  {cat.name}
                </span>
              </button>
            );
          })}
        </div>
      </section>

      {/* Dynamic Recommended section using real-time client filter */}
      <section className="mb-8">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-sm font-semibold tracking-tight text-brand-navy">
            {selectedCategory ? `${selectedCategory} Helpers` : "Helpers Near You"}
          </h2>
          <span className="text-xs font-semibold text-brand-skyBlue bg-brand-skyBlue/10 px-2 py-0.5 rounded-full">
            {filteredHelpers.length} found
          </span>
        </div>

        {filteredHelpers.length === 0 ? (
          <div className="py-10 text-center">
            <p className="text-slate-400 text-sm">No helpers matching filters.</p>
            <button 
              onClick={() => { setSelectedCategory(null); setSearchQuery(""); }} 
              className="text-xs text-brand-skyBlue font-semibold mt-2 underline"
            >
              Reset Search
            </button>
          </div>
        ) : (
          <div className="flex flex-col gap-4">
            {filteredHelpers.map((helper) => (
              <GlassCard key={helper.id} className="p-4 flex gap-4 hover:scale-[1.01] transition-all">
                <div className="w-16 h-16 rounded-xl border border-white/40 overflow-hidden relative shrink-0">
                  <Image 
                    src={helper.avatar} 
                    alt={helper.name} 
                    width={64} 
                    height={64}
                    className="object-cover bg-slate-50"
                  />
                  {helper.isAvailable && (
                    <div className="absolute bottom-1 right-1 w-2.5 h-2.5 rounded-full bg-emerald-500 border border-white" />
                  )}
                </div>
                <div className="flex-1 flex flex-col justify-between">
                  <div>
                    <h3 className="font-semibold text-sm text-brand-navy font-display">{helper.name}</h3>
                    <p className="text-[11px] text-slate-400 mb-1">{helper.barangay}, {helper.city}</p>
                    <div className="flex flex-wrap gap-1">
                      {helper.categories.map((cat) => (
                        <span key={cat} className="text-[9px] font-semibold text-slate-500 bg-slate-100/80 px-1.5 py-0.5 rounded-md border border-slate-200/50">
                          {cat}
                        </span>
                      ))}
                    </div>
                  </div>
                  <div className="flex items-center justify-between mt-2 pt-2 border-t border-slate-100/50">
                    <div className="flex items-center gap-1">
                      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" className="w-3.5 h-3.5 text-amber-500">
                        <path fillRule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clipRule="evenodd" />
                      </svg>
                      <span className="text-xs font-bold text-brand-navy">{helper.rating}</span>
                      <span className="text-[10px] text-slate-400">({helper.completedJobs} jobs)</span>
                    </div>
                    <p className="text-xs font-bold text-brand-navy">
                      ₱{helper.hourlyRate}<span className="text-[10px] text-slate-400 font-normal">/hr</span>
                    </p>
                  </div>
                </div>
              </GlassCard>
            ))}
          </div>
        )}
      </section>

      {/* floating glass bottom navigation bar */}
      <GlassNav>
        <button className="flex flex-col items-center gap-0.5 text-brand-skyBlue">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" className="w-6 h-6">
            <path d="M11.47 3.84a.75.75 0 011.06 0l8.69 8.69a.75.75 0 101.06-1.06l-8.689-8.69a2.25 2.25 0 00-3.182 0l-8.69 8.69a.75.75 0 001.061 1.06l8.69-8.69z" />
            <path d="M12 5.432l8.159 8.159c.03.03.06.058.091.086v6.198c0 1.035-.84 1.875-1.875 1.875H15a.75.75 0 01-.75-.75v-4.5a.75.75 0 00-.75-.75h-3a.75.75 0 00-.75.75v4.5A.75.75 0 019 22.5H5.625a1.875 1.875 0 01-1.875-1.875v-6.198a2.29 2.29 0 00.091-.086L12 5.43z" />
          </svg>
          <span className="text-[9px] font-semibold">Home</span>
        </button>
        <button className="flex flex-col items-center gap-0.5 text-slate-400 hover:text-brand-skyBlue">
          <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-6 h-6">
            <path strokeLinecap="round" strokeLinejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
          <span className="text-[9px] font-medium">History</span>
        </button>
        <button className="flex flex-col items-center gap-0.5 text-slate-400 hover:text-brand-skyBlue">
          <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-6 h-6">
            <path strokeLinecap="round" strokeLinejoin="round" d="M15.75 6a3.75 3.75 0 11-7.5 0 3.75 3.75 0 017.5 0zM4.501 20.118a7.5 7.5 0 0114.998 0A17.933 17.933 0 0112 21.75c-2.676 0-5.216-.584-7.499-1.632z" />
          </svg>
          <span className="text-[9px] font-medium">Profile</span>
        </button>
      </GlassNav>
    </div>
  );
}
