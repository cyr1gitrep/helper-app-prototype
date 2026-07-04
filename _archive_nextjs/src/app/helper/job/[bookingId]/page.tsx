'use client';

import React, { use } from 'react';
import { useRouter } from 'next/navigation';
import { GlassCard } from '@/components/glass';
import { Button } from '@/components/ui/button';
import { trpc } from '@/lib/trpc/client';

export default function JobDetailPage({ params }: { params: Promise<{ bookingId: string }> }) {
  const router = useRouter();
  const { bookingId } = use(params);
  
  const { data: job, isLoading } = trpc.booking.getBooking.useQuery({ bookingId });
  const updateStatus = trpc.booking.updateBookingStatus.useMutation();

  const handleAccept = async () => {
    if (!job) return;
    try {
      await updateStatus.mutateAsync({
        bookingId,
        status: 'accepted',
        title: 'Booking Accepted',
        description: 'The helper has accepted your booking and will prepare for the job.',
      });
      router.push(`/helper/active/${bookingId}`);
    } catch (error) {
      console.error(error);
      alert('Failed to accept job.');
    }
  };

  const handleDecline = async () => {
    if (!job) return;
    try {
      await updateStatus.mutateAsync({
        bookingId,
        status: 'cancelled',
        title: 'Booking Declined',
        description: 'The helper declined the booking. Please request another helper.',
      });
      router.push('/helper/jobs');
    } catch (error) {
      console.error(error);
      alert('Failed to decline job.');
    }
  };

  if (isLoading) {
    return <div className="p-8 text-center animate-pulse text-slate-500">Loading details...</div>;
  }

  if (!job) {
    return <div className="p-8 text-center">Job not found.</div>;
  }

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-4">
      <div className="flex items-center gap-3 mb-6">
        <button onClick={() => router.back()} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
        <div>
          <h1 className="text-2xl font-semibold text-slate-900">Job Request</h1>
          <p className="text-slate-500 text-sm">Review details</p>
        </div>
      </div>

      <GlassCard intensity="medium" className="p-6 flex flex-col gap-6">
        <div>
          <h2 className="text-2xl font-bold text-slate-900 mb-2">{job.title}</h2>
          <div className="inline-block px-2.5 py-1 rounded bg-amber-100 text-amber-800 text-xs font-bold uppercase tracking-wide">
            {job.status}
          </div>
        </div>

        <div className="grid grid-cols-2 gap-4 bg-slate-50 p-4 rounded-xl border border-slate-100">
          <div>
            <p className="text-xs text-slate-500 font-medium mb-1">Requested Time</p>
            <p className="text-sm font-semibold text-slate-900">{new Date(job.dateTime).toLocaleString()}</p>
          </div>
          <div>
            <p className="text-xs text-slate-500 font-medium mb-1">Est. Duration</p>
            <p className="text-sm font-semibold text-slate-900">{job.estimatedDuration} hrs</p>
          </div>
          <div className="col-span-2">
            <p className="text-xs text-slate-500 font-medium mb-1">Total Offer</p>
            <p className="text-xl font-bold text-slate-900">${job.initialPriceOffer}</p>
          </div>
        </div>

        <div>
          <h3 className="font-semibold text-slate-900 mb-2">Location</h3>
          <p className="text-sm text-slate-600 flex items-start gap-2">
            <svg className="w-5 h-5 text-slate-400 mt-0.5 shrink-0" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
            </svg>
            {job.location}
          </p>
        </div>

        <div>
          <h3 className="font-semibold text-slate-900 mb-2">Job Description</h3>
          <p className="text-sm text-slate-600 leading-relaxed bg-white/50 p-3 rounded-lg border border-slate-100">
            {job.description}
          </p>
        </div>
      </GlassCard>

      {job.status === 'pending' && (
        <div className="fixed bottom-0 left-0 right-0 p-4 bg-white/80 backdrop-blur-md border-t border-slate-200 z-10 max-w-[390px] mx-auto flex gap-3">
          <Button variant="outline" size="lg" className="flex-1 rounded-xl h-12 text-base text-red-600 hover:text-red-700 hover:bg-red-50 border-red-200" onClick={handleDecline} disabled={updateStatus.isPending}>
            Decline
          </Button>
          <Button size="lg" className="flex-1 rounded-xl h-12 text-base shadow-md" onClick={handleAccept} disabled={updateStatus.isPending}>
            {updateStatus.isPending ? 'Processing...' : 'Accept Job'}
          </Button>
        </div>
      )}
    </div>
  );
}
