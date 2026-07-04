// src/components/glass/GlassNav.tsx
import React, { HTMLAttributes } from 'react';

interface GlassNavProps extends HTMLAttributes<HTMLElement> {
  children: React.ReactNode;
  className?: string;
}

/**
 * GlassNav provides the container for bottom floating navigation.
 */
export function GlassNav({ children, className = '', ...props }: GlassNavProps) {
  return (
    <nav
      className={`
        fixed bottom-6 left-1/2 -translate-x-1/2
        w-[90%] max-w-[390px] h-16
        backdrop-blur-[20px] bg-white/55 border border-white/50
        rounded-[24px] 
        shadow-[0_10px_30px_0_rgba(0,26,61,0.06)]
        flex items-center justify-around px-4
        z-50
        transition-all duration-300
        ${className}
      `}
      {...props}
    >
      {children}
    </nav>
  );
}
