'use client';

import React, { use, useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { doc, collection, onSnapshot, query, orderBy } from 'firebase/firestore';
import { db } from '@/lib/firebase/client';
import { GlassCard } from '@/components/glass';
import { BookingTimeline } from '@/components/track';
import { TimelineEntry as TimelineEntryType } from '@/types';

interface BookingData {
  id: string;
  title: string;
  status: string;
  dateTime: string;
  location: string;
  initialPriceOffer: number;
  description: string;
}

export default function BookingTrackerPage({ params }: { params: Promise<{ bookingId: string }> }) {
  const router = useRouter();
  const { bookingId } = use(params);
  
  const [booking, setBooking] = useState<BookingData | null>(null);
  const [entries, setEntries] = useState<TimelineEntryType[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    // Listen to the booking document
    const unsubscribeBooking = onSnapshot(doc(db, 'bookings', bookingId), (snapshot) => {
      if (snapshot.exists()) {
        setBooking(snapshot.data() as BookingData);
      }
    });

    // Listen to the statusLog subcollection for timeline events
    const q = query(
      collection(db, 'bookings', bookingId, 'statusLog'),
      orderBy('timestamp', 'asc')
    );
    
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

  if (isLoading) {
    return (
      <div className="flex flex-col min-h-screen px-4 pt-4 animate-pulse">
        <div className="h-24 bg-slate-200 rounded-3xl w-full mb-6"></div>
        <div className="h-8 bg-slate-200 rounded w-1/3 mb-4"></div>
        <div className="space-y-4">
          <div className="h-16 bg-slate-200 rounded-xl w-full"></div>
          <div className="h-16 bg-slate-200 rounded-xl w-full"></div>
        </div>
      </div>
    );
  }

  if (!booking) {
    return <div className="p-4 text-center">Booking not found.</div>;
  }

  return (
    <div className="flex flex-col min-h-screen pb-24">
      {/* Header */}
      <div className="flex items-center gap-3 px-4 pt-4 mb-4">
        <button onClick={() => router.push('/customer/home')} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
        <div>
          <h1 className="text-xl font-semibold text-slate-900">Job Status</h1>
          <p className="text-slate-500 text-sm">{booking.title}</p>
        </div>
      </div>

      <div className="px-4 mb-6">
        <GlassCard intensity="medium" className="p-4 flex flex-col gap-2">
          <div className="flex justify-between items-center">
            <span className="text-sm font-medium text-slate-500">Scheduled for</span>
            <span className="text-sm font-semibold text-slate-900">{new Date(booking.dateTime).toLocaleString()}</span>
          </div>
          <div className="flex justify-between items-center">
            <span className="text-sm font-medium text-slate-500">Location</span>
            <span className="text-sm font-medium text-slate-900">{booking.location}</span>
          </div>
          <div className="flex justify-between items-center border-t border-slate-100 pt-2 mt-1">
            <span className="text-sm font-medium text-slate-500">Total agreed</span>
            <span className="text-sm font-bold text-slate-900">${booking.initialPriceOffer}</span>
          </div>
        </GlassCard>
      </div>

      <div className="px-4">
        <h2 className="text-lg font-semibold text-slate-900 mb-4">Tracker</h2>
        <GlassCard intensity="low" className="p-6">
          <BookingTimeline entries={entries} />
        </GlassCard>
      </div>
    </div>
  );
}
