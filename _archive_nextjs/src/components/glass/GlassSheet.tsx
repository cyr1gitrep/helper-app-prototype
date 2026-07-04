import React from 'react';
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetDescription, SheetTrigger } from '@/components/ui/sheet';

interface GlassSheetProps {
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  trigger?: React.ReactElement;
  title?: React.ReactNode;
  description?: React.ReactNode;
  children: React.ReactNode;
  side?: 'top' | 'right' | 'bottom' | 'left';
  className?: string;
}

export function GlassSheet({ open, onOpenChange, trigger, title, description, children, side = 'bottom', className = '' }: GlassSheetProps) {
  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      {trigger && <SheetTrigger render={trigger} />}
      <SheetContent side={side} className={`border-white/50 bg-white/45 backdrop-blur-[24px] shadow-[0_-12px_40px_0_rgba(0,26,61,0.06)] ${side === 'bottom' ? 'rounded-t-[32px]' : ''} ${className}`}>
        {(title || description) && (
          <SheetHeader className="mb-4">
            {title && <SheetTitle className="text-slate-900">{title}</SheetTitle>}
            {description && <SheetDescription className="text-slate-600">{description}</SheetDescription>}
          </SheetHeader>
        )}
        {children}
      </SheetContent>
    </Sheet>
  );
}
