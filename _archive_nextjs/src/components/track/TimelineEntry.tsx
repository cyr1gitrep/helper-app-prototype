import React from 'react';
import { TimelineEntry as TimelineEntryType } from '@/types';
import { TimelineEntryBadge } from './TimelineEntryBadge';

interface TimelineEntryProps {
  entry: TimelineEntryType;
  isLast?: boolean;
}

export function TimelineEntry({ entry, isLast }: TimelineEntryProps) {
  const statusColors = {
    pending: 'bg-yellow-500',
    accepted: 'bg-blue-500',
    started: 'bg-indigo-500',
    completed: 'bg-green-500',
    cancelled: 'bg-red-500',
    payment_processed: 'bg-emerald-500'
  };

  const color = statusColors[entry.status] || 'bg-slate-400';

  return (
    <div className="flex gap-4">
      <div className="flex flex-col items-center">
        <div className={`w-3.5 h-3.5 rounded-full ${color} mt-1`} />
        {!isLast && <div className="w-0.5 bg-slate-200 h-full my-2 min-h-12" />}
      </div>
      <div className="pb-6 flex-1">
        <div className="flex items-center justify-between">
          <h4 className="font-medium text-slate-900">{entry.title}</h4>
          <TimelineEntryBadge status={entry.status} />
        </div>
        {entry.description && <p className="text-sm text-slate-600 mt-1">{entry.description}</p>}
        <time className="text-xs text-slate-400 mt-1.5 block">
          {new Date(entry.timestamp).toLocaleString()}
        </time>
      </div>
    </div>
  );
}
