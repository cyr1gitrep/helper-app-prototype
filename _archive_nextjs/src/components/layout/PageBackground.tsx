// src/components/layout/PageBackground.tsx
import React from 'react';

/**
 * PageBackground component provides the ultra-premium background.
 * It uses very faint gradient glows matching the sky blue and teal shades of the HELPER brand logo,
 * keeping the layout clean and readable.
 */
export function PageBackground() {
  return (
    <div className="fixed inset-0 -z-10 overflow-hidden bg-slate-50">
      {/* Sky Blue top-left blur */}
      <div 
        className="absolute -top-40 -left-40 w-96 h-96 rounded-full bg-[#0099FF]/10 blur-[100px]" 
        style={{ contentVisibility: 'auto' }}
      />
      
      {/* Teal bottom-right blur */}
      <div 
        className="absolute bottom-20 -right-20 w-96 h-96 rounded-full bg-[#00CC99]/8 blur-[120px]" 
        style={{ contentVisibility: 'auto' }}
      />
      
      {/* Soft overlay grid or noise texture if desired, keeping it super subtle */}
      <div className="absolute inset-0 bg-white/40 backdrop-blur-[1px]" />
    </div>
  );
}
