'use client';

import React from 'react';
import Link from 'next/link';
import { GlassCard } from '@/components/glass';
import { BottomNav } from '@/components/layout/BottomNav';
import { useAuth } from '@/hooks/useAuth';
import { trpc } from '@/lib/trpc/client';

export default function HelperDashboard() {
  const { displayName, uid } = useAuth();
  
  const { data: bookings, isLoading } = trpc.booking.listHelperBookings.useQuery(
    { helperId: uid || '' },
    { enabled: !!uid }
  );

  const pendingRequests = bookings?.filter(b => b.status === 'pending') || [];
  const activeJobs = bookings?.filter(b => ['accepted', 'en_route', 'in_progress'].includes(b.status as string)) || [];

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-8">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">
          Hi, {displayName ? displayName.split(' ')[0] : 'Hero'} 👋
        </h1>
        <p className="text-slate-600">Here&apos;s your summary for today.</p>
      </div>

      <div className="grid grid-cols-2 gap-4 mb-8">
        <GlassCard intensity="low" className="p-4 flex flex-col justify-center">
          <span className="text-sm font-medium text-slate-500 mb-1">Today&apos;s Est.</span>
          <span className="text-2xl font-bold text-slate-900">$125.00</span>
        </GlassCard>
        <GlassCard intensity="low" className="p-4 flex flex-col justify-center">
          <span className="text-sm font-medium text-slate-500 mb-1">Active Jobs</span>
          <span className="text-2xl font-bold text-slate-900">{activeJobs.length}</span>
        </GlassCard>
      </div>

      <div className="mb-4 flex items-center justify-between">
        <h2 className="text-lg font-semibold text-slate-900">Incoming Requests</h2>
        <Link href="/helper/jobs" className="text-sm text-blue-600 font-medium">View all</Link>
      </div>

      <div className="flex flex-col gap-4 mb-8">
        {isLoading ? (
          <div className="animate-pulse h-24 bg-slate-200 rounded-2xl w-full"></div>
        ) : pendingRequests.length === 0 ? (
          <div className="text-center py-8 text-slate-500 bg-white/40 rounded-xl text-sm">
            No new requests right now.
          </div>
        ) : (
          pendingRequests.slice(0, 3).map((job) => (
            <Link key={job.id} href={`/helper/job/${job.id}`}>
              <GlassCard intensity="medium" className="p-4 flex items-center justify-between hover:bg-white/60 transition-colors border-l-4 border-l-amber-500">
                <div>
                  <h3 className="font-semibold text-slate-900">{job.title}</h3>
                  <p className="text-xs text-slate-500">{new Date(job.dateTime as string).toLocaleString()}</p>
                  <p className="text-xs text-slate-600 mt-1">{job.location}</p>
                </div>
                <div className="text-right">
                  <p className="font-bold text-slate-900">${job.initialPriceOffer}</p>
                  <span className="text-[10px] uppercase font-bold text-amber-600 tracking-wider">New</span>
                </div>
              </GlassCard>
            </Link>
          ))
        )}
      </div>

      {activeJobs.length > 0 && (
        <>
          <div className="mb-4 flex items-center justify-between">
            <h2 className="text-lg font-semibold text-slate-900">Active Job</h2>
          </div>
          <Link href={`/helper/active/${activeJobs[0].id}`}>
            <GlassCard intensity="medium" className="p-4 flex items-center justify-between hover:bg-white/60 transition-colors border-l-4 border-l-blue-500">
              <div>
                <h3 className="font-semibold text-slate-900">{activeJobs[0].title}</h3>
                <p className="text-xs text-slate-500">{new Date(activeJobs[0].dateTime as string).toLocaleDateString()}</p>
              </div>
              <div className="bg-blue-100 text-blue-700 text-xs font-bold px-3 py-1.5 rounded-full uppercase tracking-wide">
                {activeJobs[0].status.replace('_', ' ')}
              </div>
            </GlassCard>
          </Link>
        </>
      )}

      <BottomNav role="helper" />
    </div>
  );
}
