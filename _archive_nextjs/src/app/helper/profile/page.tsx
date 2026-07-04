'use client';

import React, { useState, useEffect } from 'react';
import { GlassCard } from '@/components/glass';
import { BottomNav } from '@/components/layout/BottomNav';
import { AvatarBadge } from '@/components/shared';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { trpc } from '@/lib/trpc/client';
import { useAuth } from '@/hooks/useAuth';

export default function HelperProfilePage() {
  const { uid, displayName } = useAuth();
  
  const { data: helper, isLoading, refetch } = trpc.helper.getProfile.useQuery(
    { helperId: uid || '' },
    { enabled: !!uid }
  );

  const updateProfile = trpc.helper.updateProfile.useMutation();

  const [formData, setFormData] = useState({
    bio: '',
    hourlyRate: 0,
  });

  useEffect(() => {
    if (helper) {
      setFormData({
        bio: helper.bio || '',
        hourlyRate: helper.hourlyRate || 0,
      });
    }
  }, [helper]);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: e.target.value }));
  };

  const handleNumberChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: Number(e.target.value) }));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!uid) return;

    try {
      await updateProfile.mutateAsync({
        helperId: uid,
        bio: formData.bio,
        hourlyRate: formData.hourlyRate,
      });
      alert('Profile updated successfully!');
      refetch();
    } catch (err) {
      console.error(err);
      alert('Failed to update profile.');
    }
  };

  return (
    <div className="flex flex-col min-h-screen pb-24 px-4 pt-8">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">Your Profile</h1>
        <p className="text-slate-500 text-sm">Manage how customers see you</p>
      </div>

      {isLoading ? (
        <div className="animate-pulse space-y-4">
          <div className="h-48 bg-slate-200 rounded-2xl w-full"></div>
          <div className="h-64 bg-slate-200 rounded-2xl w-full"></div>
        </div>
      ) : (
        <>
          <GlassCard intensity="medium" className="p-6 mb-6 text-center flex flex-col items-center">
            <div className="mb-4">
              <AvatarBadge 
                src={helper?.selfieUrl} 
                fallback={displayName?.substring(0, 2).toUpperCase() || 'ME'} 
                isVerified={helper?.isVerified}
                size="lg"
              />
            </div>
            <h2 className="text-xl font-bold text-slate-900 mb-4">{displayName}</h2>
            
            <div className="flex gap-6 w-full justify-center">
              <div className="flex flex-col items-center">
                <span className="text-xl font-bold text-slate-800 flex items-center gap-1">
                  <svg className="w-5 h-5 text-amber-500 fill-current" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
                  </svg>
                  {helper?.rating}
                </span>
                <span className="text-xs text-slate-500 font-medium">Rating</span>
              </div>
              <div className="w-px bg-slate-200"></div>
              <div className="flex flex-col items-center">
                <span className="text-xl font-bold text-slate-800">{helper?.completedJobs}</span>
                <span className="text-xs text-slate-500 font-medium">Jobs</span>
              </div>
            </div>
          </GlassCard>

          <form onSubmit={handleSubmit} className="flex flex-col gap-4">
            <div className="flex flex-col gap-2">
              <label className="text-sm font-medium text-slate-700">Hourly Rate ($)</label>
              <Input 
                type="number" 
                name="hourlyRate" 
                value={formData.hourlyRate} 
                onChange={handleNumberChange} 
                min={1} 
                required 
                className="bg-white/60" 
              />
            </div>

            <div className="flex flex-col gap-2">
              <label className="text-sm font-medium text-slate-700">Bio / About Me</label>
              <textarea 
                name="bio" 
                value={formData.bio} 
                onChange={handleChange} 
                required 
                rows={4}
                placeholder="Tell customers about your experience..." 
                className="flex w-full rounded-md border border-slate-200 bg-white/60 px-3 py-2 text-sm ring-offset-white placeholder:text-slate-500 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-slate-950 focus-visible:ring-offset-2" 
              />
            </div>

            <Button type="submit" disabled={updateProfile.isPending} className="w-full h-12 mt-4 text-base rounded-xl">
              {updateProfile.isPending ? 'Saving...' : 'Save Profile'}
            </Button>
          </form>
        </>
      )}

      <BottomNav role="helper" />
    </div>
  );
}
