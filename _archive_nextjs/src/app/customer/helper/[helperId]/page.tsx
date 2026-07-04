'use client';

import React, { use } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { GlassCard } from '@/components/glass';
import { AvatarBadge } from '@/components/shared';
import { Button } from '@/components/ui/button';
import { trpc } from '@/lib/trpc/client';

export default function HelperProfilePage({ params }: { params: Promise<{ helperId: string }> }) {
  const router = useRouter();
  const { helperId } = use(params);
  const { data: helper, isLoading } = trpc.helper.getProfile.useQuery({ helperId });

  if (isLoading) {
    return (
      <div className="flex flex-col min-h-screen px-4 pt-4 animate-pulse">
        <div className="h-48 bg-slate-200 rounded-3xl w-full mb-4"></div>
        <div className="h-8 bg-slate-200 rounded w-1/3 mb-2"></div>
        <div className="h-4 bg-slate-200 rounded w-2/3 mb-6"></div>
      </div>
    );
  }

  if (!helper) {
    return <div className="p-4 text-center">Helper not found</div>;
  }

  return (
    <div className="flex flex-col min-h-screen pb-24">
      {/* Header / Actions */}
      <div className="flex items-center justify-between mb-6">
        <button onClick={() => router.back()} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
      </div>

      <GlassCard intensity="medium" className="p-6 mb-6 text-center flex flex-col items-center">
        <div className="mb-4">
          <AvatarBadge 
            src={helper.selfieUrl} 
            fallback={helper.fullName?.substring(0, 2).toUpperCase() || 'NA'} 
            isVerified={helper.isVerified}
            size="lg"
          />
        </div>
        <h1 className="text-2xl font-bold text-slate-900 mb-1">{helper.fullName}</h1>
        <p className="text-slate-500 text-sm mb-4">Helper since {new Date(helper.createdAt).getFullYear()}</p>
        
        <div className="flex gap-6 w-full justify-center">
          <div className="flex flex-col items-center">
            <span className="text-xl font-bold text-slate-800 flex items-center gap-1">
              <svg className="w-5 h-5 text-amber-500 fill-current" viewBox="0 0 20 20">
                <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
              </svg>
              {helper.rating}
            </span>
            <span className="text-xs text-slate-500 font-medium">Rating</span>
          </div>
          <div className="w-px bg-slate-200"></div>
          <div className="flex flex-col items-center">
            <span className="text-xl font-bold text-slate-800">${helper.hourlyRate}</span>
            <span className="text-xs text-slate-500 font-medium">per hour</span>
          </div>
          <div className="w-px bg-slate-200"></div>
          <div className="flex flex-col items-center">
            <span className="text-xl font-bold text-slate-800">{helper.completedJobs}</span>
            <span className="text-xs text-slate-500 font-medium">Jobs done</span>
          </div>
        </div>
      </GlassCard>

      <div className="px-1 mb-6">
        <h2 className="text-lg font-semibold text-slate-900 mb-2">About me</h2>
        <p className="text-slate-600 text-sm leading-relaxed">
          {helper.bio}
        </p>
      </div>

      <div className="fixed bottom-0 left-0 right-0 p-4 bg-white/80 backdrop-blur-md border-t border-slate-200 z-10 max-w-[390px] mx-auto">
        <Link href={`/customer/book/${helper.uid}`} className="w-full">
          <Button size="lg" className="w-full rounded-xl text-base h-12 shadow-md">
            Book {helper.fullName?.split(' ')[0]}
          </Button>
        </Link>
      </div>
    </div>
  );
}
