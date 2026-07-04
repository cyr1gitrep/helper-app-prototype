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
  location: string;
  estimatedDuration: number;
  initialPriceOffer: number;
}

export default function HelperJobsPage() {
  const { uid } = useAuth();
  
  const { data: bookings, isLoading } = trpc.booking.listHelperBookings.useQuery(
    { helperId: uid || '' },
    { enabled: !!uid }
  );

  const pendingRequests = bookings?.filter(b => b.status === 'pending') || [];

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-8">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">Incoming Requests</h1>
        <p className="text-slate-500 text-sm">Review and accept new job offers</p>
      </div>

      <div className="flex flex-col gap-4">
        {isLoading ? (
          <div className="animate-pulse space-y-4">
            <div className="h-28 bg-slate-200 rounded-2xl w-full"></div>
            <div className="h-28 bg-slate-200 rounded-2xl w-full"></div>
          </div>
        ) : pendingRequests.length === 0 ? (
          <div className="text-center py-12 text-slate-500 bg-white/40 rounded-xl">
            No new job requests at the moment.
          </div>
        ) : (
          (pendingRequests as BookingData[]).map((job) => (
            <Link key={job.id} href={`/helper/job/${job.id}`}>
              <GlassCard intensity="medium" className="p-5 flex flex-col gap-3 hover:bg-white/60 transition-colors border-l-4 border-l-amber-500">
                <div className="flex justify-between items-start">
                  <div>
                    <h2 className="font-semibold text-slate-900 text-lg leading-tight">{job.title}</h2>
                    <p className="text-xs text-slate-500 mt-1">{new Date(job.dateTime).toLocaleString()}</p>
                  </div>
                  <div className="text-right flex flex-col items-end">
                    <span className="font-bold text-xl text-slate-900">${job.initialPriceOffer}</span>
                    <span className="text-[10px] font-bold px-2 py-0.5 rounded bg-amber-100 text-amber-700 uppercase tracking-wider mt-1">Pending</span>
                  </div>
                </div>
                <div className="flex items-center gap-1.5 text-slate-600 text-sm">
                  <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
                  </svg>
                  <span className="truncate">{job.location}</span>
                </div>
                <div className="flex items-center gap-1.5 text-slate-600 text-sm">
                  <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                  <span>Est. {job.estimatedDuration} hrs</span>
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
