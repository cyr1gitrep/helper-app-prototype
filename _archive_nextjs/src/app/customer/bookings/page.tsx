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
  status: string;
  dateTime: string;
  description: string;
}

export default function BookingsHistoryPage() {
  const { uid } = useAuth();
  
  // Safe to pass uid, if it's null, we can skip or wait
  const { data: bookings, isLoading } = trpc.booking.listCustomerBookings.useQuery(
    { customerId: uid || '' },
    { enabled: !!uid }
  );

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-8">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">Your Bookings</h1>
        <p className="text-slate-500 text-sm">Track active jobs and view history</p>
      </div>

      <div className="flex flex-col gap-4">
        {isLoading ? (
          <div className="animate-pulse space-y-4">
            <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
            <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
          </div>
        ) : !bookings || bookings.length === 0 ? (
          <div className="text-center py-12 text-slate-500 bg-white/40 rounded-xl">
            You don&apos;t have any bookings yet.
          </div>
        ) : (
          (bookings as BookingData[]).map((booking) => (
            <Link key={String(booking.id)} href={`/customer/booking/${String(booking.id)}`}>
              <GlassCard intensity="medium" className="p-4 flex flex-col gap-3 hover:bg-white/60 transition-colors relative overflow-hidden">
                <div className="flex justify-between items-start">
                  <div>
                    <h2 className="font-semibold text-slate-900">{booking.title}</h2>
                    <p className="text-xs text-slate-500">{new Date(booking.dateTime).toLocaleDateString()}</p>
                  </div>
                  <span className={`text-xs font-bold px-2 py-1 rounded-full uppercase tracking-wider ${
                    booking.status === 'completed' ? 'bg-green-100 text-green-700' :
                    booking.status === 'pending' ? 'bg-amber-100 text-amber-700' :
                    booking.status === 'in_progress' ? 'bg-blue-100 text-blue-700' :
                    'bg-slate-100 text-slate-700'
                  }`}>
                    {booking.status.replace('_', ' ')}
                  </span>
                </div>
                <div className="text-sm text-slate-600 line-clamp-1">
                  {booking.description}
                </div>
              </GlassCard>
            </Link>
          ))
        )}
      </div>

      <BottomNav role="customer" />
    </div>
  );
}
