import React from 'react';
import Image from 'next/image';

interface AvatarBadgeProps {
  src?: string;
  fallback: string;
  size?: 'sm' | 'md' | 'lg';
  isVerified?: boolean;
}

export function AvatarBadge({ src, fallback, size = 'md', isVerified = false }: AvatarBadgeProps) {
  const sizeClasses = {
    sm: 'w-8 h-8 text-xs',
    md: 'w-12 h-12 text-sm',
    lg: 'w-16 h-16 text-base'
  };

  return (
    <div className={`relative inline-block ${sizeClasses[size]}`}>
      <div className="w-full h-full rounded-full overflow-hidden bg-slate-200 flex items-center justify-center text-slate-600 font-medium">
        {src ? (
          <Image src={src} alt={fallback} fill className="object-cover" />
        ) : (
          <span>{fallback.substring(0, 2).toUpperCase()}</span>
        )}
      </div>
      {isVerified && (
        <div className="absolute -bottom-0.5 -right-0.5 w-1/3 h-1/3 bg-blue-500 rounded-full border-2 border-white flex items-center justify-center min-w-3 min-h-3">
          <svg className="w-3/4 h-3/4 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={3} d="M5 13l4 4L19 7" />
          </svg>
        </div>
      )}
    </div>
  );
}
