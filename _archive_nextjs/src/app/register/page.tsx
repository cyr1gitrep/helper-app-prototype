import React from 'react';
import Link from 'next/link';
import { GlassCard } from '@/components/glass';

export default function RoleSelectionPage() {
  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] w-full max-w-sm mx-auto px-4">
      <div className="w-full mb-8 text-center">
        <h1 className="text-3xl font-semibold text-slate-900 mb-2">Join HELPER</h1>
        <p className="text-slate-600">How would you like to use the platform?</p>
      </div>

      <div className="flex flex-col gap-4 w-full">
        <GlassCard intensity="medium" className="w-full p-6 text-center hover:bg-white/60 transition-colors cursor-pointer group relative overflow-hidden">
          <Link href="/register/customer" className="absolute inset-0 z-10" aria-label="Register as Customer" />
          <div className="mb-4 bg-blue-100 w-12 h-12 rounded-full flex items-center justify-center mx-auto text-blue-600 group-hover:scale-110 transition-transform">
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
            </svg>
          </div>
          <h2 className="text-lg font-medium text-slate-800 mb-2">I need help</h2>
          <p className="text-sm text-slate-500">Find trusted local heroes to help you with your everyday tasks.</p>
        </GlassCard>

        <GlassCard intensity="medium" className="w-full p-6 text-center hover:bg-white/60 transition-colors cursor-pointer group relative overflow-hidden">
          <Link href="/register/helper" className="absolute inset-0 z-10" aria-label="Register as Helper" />
          <div className="mb-4 bg-indigo-100 w-12 h-12 rounded-full flex items-center justify-center mx-auto text-indigo-600 group-hover:scale-110 transition-transform">
            <svg className="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 13.255A23.931 23.931 0 0112 15c-3.183 0-6.22-.62-9-1.745M16 6V4a2 2 0 00-2-2h-4a2 2 0 00-2 2v2m4 6h.01M5 20h14a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
            </svg>
          </div>
          <h2 className="text-lg font-medium text-slate-800 mb-2">I want to offer help</h2>
          <p className="text-sm text-slate-500">Sign up as a Helper, offer your skills, and start earning today.</p>
        </GlassCard>
      </div>

      <div className="mt-8 text-center text-sm text-slate-500">
        Already have an account?{' '}
        <Link href="/login" className="text-blue-600 font-medium hover:underline">
          Log in
        </Link>
      </div>
    </div>
  );
}
