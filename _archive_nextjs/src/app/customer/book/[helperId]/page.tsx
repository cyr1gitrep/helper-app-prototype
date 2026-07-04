'use client';

import React, { useState, use } from 'react';
import { useRouter } from 'next/navigation';
import { GlassCard } from '@/components/glass';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { trpc } from '@/lib/trpc/client';
import { useAuth } from '@/hooks/useAuth';

export default function BookingPage({ params }: { params: Promise<{ helperId: string }> }) {
  const router = useRouter();
  const { helperId } = use(params);
  const { uid } = useAuth();
  const { data: helper } = trpc.helper.getProfile.useQuery({ helperId });
  const createBooking = trpc.booking.createBooking.useMutation();

  const [formData, setFormData] = useState({
    title: '',
    description: '',
    location: '',
    dateTime: '',
    estimatedDuration: 2,
    initialPriceOffer: helper?.hourlyRate ? helper.hourlyRate * 2 : 50,
  });

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: e.target.value }));
  };

  const handleNumberChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: Number(e.target.value) }));
  };

  // Recalculate default price if duration changes
  const handleDurationChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const duration = Number(e.target.value);
    setFormData((prev) => ({ 
      ...prev, 
      estimatedDuration: duration,
      initialPriceOffer: helper?.hourlyRate ? helper.hourlyRate * duration : prev.initialPriceOffer
    }));
  };

  const downpayment = formData.initialPriceOffer * 0.5;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!uid) return;

    try {
      const result = await createBooking.mutateAsync({
        customerId: uid,
        helperId,
        title: formData.title,
        description: formData.description,
        location: formData.location,
        dateTime: formData.dateTime,
        estimatedDuration: formData.estimatedDuration,
        initialPriceOffer: formData.initialPriceOffer,
        downpayment,
      });

      // M2: Mocking payment step, directly route to tracker
      router.push(`/customer/booking/${result.bookingId}`);
    } catch (error) {
      console.error('Failed to create booking:', error);
      alert('Failed to submit booking request.');
    }
  };

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-4">
      <div className="flex items-center gap-3 mb-6">
        <button onClick={() => router.back()} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
        <div>
          <h1 className="text-2xl font-semibold text-slate-900">Request Help</h1>
          <p className="text-slate-500 text-sm">Booking {helper?.fullName}</p>
        </div>
      </div>

      <GlassCard intensity="medium" className="p-6">
        <form onSubmit={handleSubmit} className="flex flex-col gap-4">
          
          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Job Title</label>
            <Input name="title" value={formData.title} onChange={handleChange} required placeholder="e.g. Fix leaking sink" className="bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Description</label>
            <textarea 
              name="description" 
              value={formData.description} 
              onChange={handleChange} 
              required 
              rows={3}
              placeholder="Provide details about the issue..." 
              className="flex w-full rounded-md border border-slate-200 bg-white/60 px-3 py-2 text-sm ring-offset-white placeholder:text-slate-500 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-slate-950 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50" 
            />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Location</label>
            <Input name="location" value={formData.location} onChange={handleChange} required placeholder="123 Main St, Unit 4B" className="bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Date & Time</label>
            <Input type="datetime-local" name="dateTime" value={formData.dateTime} onChange={handleChange} required className="bg-white/60" />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="flex flex-col gap-2">
              <label className="text-sm font-medium text-slate-700">Est. Hours</label>
              <Input type="number" name="estimatedDuration" value={formData.estimatedDuration} onChange={handleDurationChange} min={1} required className="bg-white/60" />
            </div>
            <div className="flex flex-col gap-2">
              <label className="text-sm font-medium text-slate-700">Total Offer ($)</label>
              <Input type="number" name="initialPriceOffer" value={formData.initialPriceOffer} onChange={handleNumberChange} min={1} required className="bg-white/60" />
            </div>
          </div>

          <div className="mt-4 p-4 bg-slate-100 rounded-xl border border-slate-200 flex justify-between items-center">
            <div>
              <p className="text-sm font-medium text-slate-700">50% Downpayment</p>
              <p className="text-xs text-slate-500">Required to secure booking</p>
            </div>
            <div className="text-xl font-bold text-slate-900">${downpayment.toFixed(2)}</div>
          </div>

          <Button type="submit" disabled={createBooking.isPending} className="w-full h-12 mt-2 text-base rounded-xl">
            {createBooking.isPending ? 'Processing...' : `Pay $${downpayment.toFixed(2)} & Request`}
          </Button>

        </form>
      </GlassCard>
    </div>
  );
}
