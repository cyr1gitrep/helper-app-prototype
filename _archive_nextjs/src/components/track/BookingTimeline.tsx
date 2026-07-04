import React from 'react';
import { TimelineEntry } from './TimelineEntry';
import { TimelineEntry as TimelineEntryType } from '@/types';

interface BookingTimelineProps {
  entries: TimelineEntryType[];
}

export function BookingTimeline({ entries }: BookingTimelineProps) {
  if (!entries || entries.length === 0) {
    return (
      <div className="p-6 text-center text-slate-500 text-sm bg-slate-50 rounded-xl border border-slate-100">
        No tracking events available yet.
      </div>
    );
  }

  const sortedEntries = [...entries].sort((a, b) => 
    new Date(a.timestamp).getTime() - new Date(b.timestamp).getTime()
  );

  return (
    <div className="w-full">
      <div className="relative">
        {sortedEntries.map((entry, idx) => (
          <TimelineEntry 
            key={entry.id} 
            entry={entry} 
            isLast={idx === sortedEntries.length - 1} 
          />
        ))}
      </div>
    </div>
  );
}
