'use client';

import React, { use } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { GlassCard } from '@/components/glass';
import { AvatarBadge } from '@/components/shared';
import { Button } from '@/components/ui/button';
import { trpc } from '@/lib/trpc/client';
import { SERVICE_CATEGORIES } from '@/lib/constants';

interface HelperProfileData {
  uid: string;
  fullName?: string;
  rating?: number;
  completedJobs?: number;
  hourlyRate?: number;
  selfieUrl?: string;
  isVerified?: boolean;
}

export default function CategoryPage({ params }: { params: Promise<{ categoryId: string }> }) {
  const router = useRouter();
  const { categoryId } = use(params);
  const category = SERVICE_CATEGORIES.find(c => c.id === categoryId);
  
  const { data: helpers, isLoading } = trpc.helper.listByCategory.useQuery({ categoryId });

  if (isLoading) {
    return (
      <div className="flex flex-col min-h-screen px-4 pt-4">
        <div className="animate-pulse space-y-4">
          <div className="h-8 bg-slate-200 rounded w-1/3"></div>
          <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
          <div className="h-24 bg-slate-200 rounded-2xl w-full"></div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex flex-col min-h-screen pb-20">
      <div className="flex items-center gap-3 mb-6">
        <button onClick={() => router.back()} className="w-10 h-10 flex items-center justify-center bg-white/50 rounded-full text-slate-600 hover:bg-white/80 transition-colors">
          <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
          </svg>
        </button>
        <div>
          <h1 className="text-2xl font-semibold text-slate-900">{category?.name || 'Helpers'}</h1>
          <p className="text-slate-500 text-sm">Available local heroes</p>
        </div>
      </div>

      <div className="flex flex-col gap-4">
        {helpers?.length === 0 ? (
          <div className="text-center py-12 text-slate-500">
            No helpers found for this category yet.
          </div>
        ) : (
          (helpers as unknown as HelperProfileData[])?.map((helper) => (
            <Link key={helper.uid} href={`/customer/helper/${helper.uid}`}>
              <GlassCard intensity="medium" className="p-4 flex gap-4 hover:bg-white/60 transition-colors">
                <AvatarBadge 
                  src={helper.selfieUrl} 
                  fallback={helper.fullName?.substring(0, 2).toUpperCase() || 'NA'} 
                  isVerified={helper.isVerified}
                  size="md"
                />
                <div className="flex-1">
                  <div className="flex justify-between items-start mb-1">
                    <h2 className="font-semibold text-slate-900">{helper.fullName}</h2>
                    <span className="font-bold text-slate-700">${helper.hourlyRate}/hr</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-slate-500 mb-2">
                    <span className="flex items-center text-amber-500 font-medium">
                      <svg className="w-4 h-4 mr-1 fill-current" viewBox="0 0 20 20">
                        <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
                      </svg>
                      {helper.rating}
                    </span>
                    <span>•</span>
                    <span>{helper.completedJobs} jobs</span>
                  </div>
                  <Button variant="secondary" size="sm" className="w-full h-8 text-xs font-medium rounded-lg bg-blue-50 text-blue-600 hover:bg-blue-100">
                    View Profile
                  </Button>
                </div>
              </GlassCard>
            </Link>
          ))
        )}
      </div>
    </div>
  );
}
