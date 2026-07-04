import React from 'react';
import { TimelineEntryStatus } from '@/types';

export function TimelineEntryBadge({ status }: { status: TimelineEntryStatus }) {
  const statusMap = {
    pending: { label: 'Pending', className: 'bg-yellow-100 text-yellow-800' },
    accepted: { label: 'Accepted', className: 'bg-blue-100 text-blue-800' },
    started: { label: 'In Progress', className: 'bg-indigo-100 text-indigo-800' },
    completed: { label: 'Completed', className: 'bg-green-100 text-green-800' },
    cancelled: { label: 'Cancelled', className: 'bg-red-100 text-red-800' },
    payment_processed: { label: 'Paid', className: 'bg-emerald-100 text-emerald-800' }
  };

  const { label, className } = statusMap[status] || { label: status, className: 'bg-slate-100 text-slate-800' };

  return (
    <span className={`text-[10px] font-semibold px-2 py-0.5 rounded-full ${className}`}>
      {label}
    </span>
  );
}
