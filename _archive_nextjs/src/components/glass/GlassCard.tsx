// src/components/glass/GlassCard.tsx
import React, { HTMLAttributes } from 'react';

interface GlassCardProps extends HTMLAttributes<HTMLDivElement> {
  children: React.ReactNode;
  className?: string;
  intensity?: 'low' | 'medium' | 'high';
}

/**
 * GlassCard is the core container component for the Liquid Glass aesthetic.
 * It provides a frosted-glass look with adjustable blur intensity.
 */
export function GlassCard({ 
  children, 
  className = '', 
  intensity = 'medium',
  ...props 
}: GlassCardProps) {
  const blurClasses = {
    low: 'backdrop-blur-[8px] bg-white/35 border-white/40',
    medium: 'backdrop-blur-[16px] bg-white/45 border-white/50 shadow-[0_8px_32px_0_rgba(0,26,61,0.04)]',
    high: 'backdrop-blur-[24px] bg-white/55 border-white/60 shadow-[0_12px_40px_0_rgba(0,26,61,0.06)]',
  };

  return (
    <div
      className={`
        rounded-[20px] 
        border 
        transition-all 
        duration-300
        ${blurClasses[intensity]} 
        ${className}
      `}
      {...props}
    >
      {children}
    </div>
  );
}
