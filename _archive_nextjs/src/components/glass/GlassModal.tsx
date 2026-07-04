import React from 'react';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription, DialogTrigger } from '@/components/ui/dialog';

interface GlassModalProps {
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  trigger?: React.ReactElement;
  title?: React.ReactNode;
  description?: React.ReactNode;
  children: React.ReactNode;
  className?: string;
  showCloseButton?: boolean;
}

export function GlassModal({ open, onOpenChange, trigger, title, description, children, className = '', showCloseButton = true }: GlassModalProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      {trigger && <DialogTrigger render={trigger} />}
      <DialogContent showCloseButton={showCloseButton} className={`sm:max-w-[425px] rounded-[24px] border-white/50 bg-white/45 backdrop-blur-[24px] shadow-[0_12px_40px_0_rgba(0,26,61,0.06)] ${className}`}>
        {(title || description) && (
          <DialogHeader>
            {title && <DialogTitle className="text-slate-900">{title}</DialogTitle>}
            {description && <DialogDescription className="text-slate-600">{description}</DialogDescription>}
          </DialogHeader>
        )}
        {children}
      </DialogContent>
    </Dialog>
  );
}
