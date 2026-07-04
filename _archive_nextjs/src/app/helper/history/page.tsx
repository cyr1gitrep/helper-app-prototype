'use client';

import React from 'react';
import Link from 'next/link';
import { GlassCard } from '@/components/glass';
import { BottomNav } from '@/components/layout/BottomNav';
import { trpc } from '@/lib/trpc/client';
import { useAuth } from '@/hooks/useAuth';

interface BookingData {
  id: string;
  title: string;
  dateTime: string;
  initialPriceOffer: number;
}

export default function HelperHistoryPage() {
  const { uid } = useAuth();
  
  const { data: bookings, isLoading } = trpc.booking.listHelperBookings.useQuery(
    { helperId: uid || '' },
    { enabled: !!uid }
  );

  const completedJobs = bookings?.filter(b => b.status === 'completed') || [];

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-8">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">Job History</h1>
        <p className="text-slate-500 text-sm">Past earnings and completed work</p>
      </div>

      <div className="flex flex-col gap-4">
        {isLoading ? (
          <div className="animate-pulse space-y-4">
            <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
            <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
          </div>
        ) : completedJobs.length === 0 ? (
          <div className="text-center py-12 text-slate-500 bg-white/40 rounded-xl">
            No completed jobs yet.
          </div>
        ) : (
          (completedJobs as BookingData[]).map((job) => (
            <Link key={job.id} href={`/helper/active/${job.id}`}>
              <GlassCard intensity="medium" className="p-4 flex flex-col gap-2 hover:bg-white/60 transition-colors border-l-4 border-l-green-500">
                <div className="flex justify-between items-start">
                  <div>
                    <h2 className="font-semibold text-slate-900 text-lg leading-tight">{job.title}</h2>
                    <p className="text-xs text-slate-500 mt-0.5">{new Date(job.dateTime).toLocaleDateString()}</p>
                  </div>
                  <div className="text-right flex flex-col items-end">
                    <span className="font-bold text-slate-900">${job.initialPriceOffer}</span>
                    <span className="text-[10px] font-bold px-2 py-0.5 rounded bg-green-100 text-green-700 uppercase tracking-wider mt-1">Done</span>
                  </div>
                </div>
              </GlassCard>
            </Link>
          ))
        )}
      </div>

      <BottomNav role="helper" />
    </div>
  );
}
