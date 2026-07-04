'use client';

import React from 'react';
import Link from 'next/link';
import { GlassCard } from '@/components/glass';
import { SERVICE_CATEGORIES } from '@/lib/constants';
import { BottomNav } from '@/components/layout/BottomNav';
import { useAuth } from '@/hooks/useAuth';

export default function CustomerDashboard() {
  const { displayName } = useAuth();

  return (
    <div className="flex flex-col min-h-screen pb-20">
      <div className="mb-6">
        <h1 className="text-2xl font-semibold text-slate-900">
          Hi, {displayName ? displayName.split(' ')[0] : 'there'} 👋
        </h1>
        <p className="text-slate-600">What do you need help with today?</p>
      </div>

      <div className="grid grid-cols-3 gap-4 mb-8">
        {SERVICE_CATEGORIES.map((category) => {
          const Icon = category.icon;
          return (
            <Link key={category.id} href={`/customer/category/${category.id}`}>
              <GlassCard intensity="low" className="p-4 flex flex-col items-center justify-center text-center hover:bg-white/60 transition-colors aspect-square gap-2">
                <div className={`w-10 h-10 rounded-full flex items-center justify-center ${category.bg} ${category.color} mb-1`}>
                  <Icon className="w-5 h-5" />
                </div>
                <span className="text-[11px] font-medium text-slate-700 leading-tight">{category.name}</span>
              </GlassCard>
            </Link>
          );
        })}
      </div>

      <div className="mb-4 flex items-center justify-between">
        <h2 className="text-lg font-semibold text-slate-900">Active Bookings</h2>
        <Link href="/customer/bookings" className="text-sm text-blue-600 font-medium">View all</Link>
      </div>

      {/* Mock Active Booking for Dashboard */}
      <Link href="/customer/bookings">
        <GlassCard intensity="medium" className="p-4 flex items-center justify-between hover:bg-white/60 transition-colors">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center text-blue-600">
              <span className="font-semibold">JC</span>
            </div>
            <div>
              <h3 className="font-medium text-slate-900">Plumbing Fix</h3>
              <p className="text-sm text-slate-500">Today, 2:00 PM</p>
            </div>
          </div>
          <div className="bg-amber-100 text-amber-700 text-xs font-medium px-2.5 py-1 rounded-full">
            In Progress
          </div>
        </GlassCard>
      </Link>

      <BottomNav role="customer" />
    </div>
  );
}
