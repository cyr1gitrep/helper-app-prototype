'use client';

import React, { use, useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { doc, collection, onSnapshot, query, orderBy } from 'firebase/firestore';
import { db } from '@/lib/firebase/client';
import { GlassCard } from '@/components/glass';
import { BookingTimeline } from '@/components/track';
import { TimelineEntry as TimelineEntryType } from '@/types';
import { Button } from '@/components/ui/button';
import { trpc } from '@/lib/trpc/client';

interface BookingData {
  id: string;
  title: string;
  status: string;
  dateTime: string;
  location: string;
  initialPriceOffer: number;
  description: string;
}

export default function HelperActiveBookingPage({ params }: { params: Promise<{ bookingId: string }> }) {
  const router = useRouter();
  const { bookingId } = use(params);
  
  const [booking, setBooking] = useState<BookingData | null>(null);
  const [entries, setEntries] = useState<TimelineEntryType[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  const updateStatus = trpc.booking.updateBookingStatus.useMutation();

  useEffect(() => {
    const unsubscribeBooking = onSnapshot(doc(db, 'bookings', bookingId), (snapshot) => {
      if (snapshot.exists()) {
        setBooking(snapshot.data() as BookingData);
      }
    });

    const q = query(collection(db, 'bookings', bookingId, 'statusLog'), orderBy('timestamp', 'asc'));
    const unsubscribeLog = onSnapshot(q, (snapshot) => {
      const logs = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      })) as TimelineEntryType[];
      setEntries(logs);
      setIsLoading(false);
    });

    return () => {
      unsubscribeBooking();
      unsubscribeLog();
    };
  }, [bookingId]);

  const handleNextStatus = async (nextStatus: string, title: string, desc: string) => {
    try {
      await updateStatus.mutateAsync({
        bookingId,
        status: nextStatus,
        title: title,
        description: desc,
      });
    } catch (err) {
      console.error(err);
      alert('Failed to update status.');
    }
  };

  if (isLoading) {
    return (
      <div className="flex flex-col min-h-screen px-4 pt-4 animate-pulse">
        <div className="h-24 bg-slate-200 rounded-3xl w-full mb-6"></div>
      </div>
    );
  }

  if (!booking) return <div className="p-4 text-center">Job not found.</div>;

  return (
    <div className="flex flex-col min-h-screen pb-32">
      <div className="flex items-center gap-3 px-4 pt-4 mb-4">
        <button onClick={() => router.push('/helper/home')} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
        <div>
          <h1 className="text-xl font-semibold text-slate-900">Manage Job</h1>
          <p className="text-slate-500 text-sm">{booking.title}</p>
        </div>
      </div>

      <div className="px-4 mb-6">
        <GlassCard intensity="medium" className="p-4 flex flex-col gap-2">
          <div className="flex justify-between items-center">
            <span className="text-sm font-medium text-slate-500">Location</span>
            <span className="text-sm font-medium text-slate-900">{booking.location}</span>
          </div>
          <div className="flex justify-between items-center border-t border-slate-100 pt-2 mt-1">
            <span className="text-sm font-medium text-slate-500">Earnings</span>
            <span className="text-sm font-bold text-slate-900">${booking.initialPriceOffer}</span>
          </div>
        </GlassCard>
      </div>

      <div className="px-4">
        <h2 className="text-lg font-semibold text-slate-900 mb-4">Job Timeline</h2>
        <GlassCard intensity="low" className="p-6">
          <BookingTimeline entries={entries} />
        </GlassCard>
      </div>

      {booking.status !== 'completed' && booking.status !== 'cancelled' && (
        <div className="fixed bottom-0 left-0 right-0 p-4 bg-white/80 backdrop-blur-md border-t border-slate-200 z-10 max-w-[390px] mx-auto">
          {booking.status === 'accepted' && (
            <Button size="lg" className="w-full rounded-xl text-base h-12 shadow-md bg-amber-600 hover:bg-amber-700" onClick={() => handleNextStatus('en_route', 'Helper En Route', 'The helper is on their way to your location.')} disabled={updateStatus.isPending}>
              {updateStatus.isPending ? 'Updating...' : 'Mark En Route'}
            </Button>
          )}
          {booking.status === 'en_route' && (
            <Button size="lg" className="w-full rounded-xl text-base h-12 shadow-md bg-blue-600 hover:bg-blue-700" onClick={() => handleNextStatus('in_progress', 'Job Started', 'The helper has arrived and started the job.')} disabled={updateStatus.isPending}>
              {updateStatus.isPending ? 'Updating...' : 'Start Job'}
            </Button>
          )}
          {booking.status === 'in_progress' && (
            <Button size="lg" className="w-full rounded-xl text-base h-12 shadow-md bg-green-600 hover:bg-green-700" onClick={() => handleNextStatus('completed', 'Job Completed', 'The job is done. Waiting for customer review and final payment.')} disabled={updateStatus.isPending}>
              {updateStatus.isPending ? 'Updating...' : 'Complete Job'}
            </Button>
          )}
        </div>
      )}
    </div>
  );
}
