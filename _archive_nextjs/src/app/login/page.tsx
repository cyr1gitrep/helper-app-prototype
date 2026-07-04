'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { signInWithEmailAndPassword } from 'firebase/auth';
import { auth } from '@/lib/firebase/client';
import { GlassCard } from '@/components/glass';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';

export default function LoginPage() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const router = useRouter();

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    setError('');

    try {
      await signInWithEmailAndPassword(auth, email, password);
      // useAuth hook will handle role sync and server action calling,
      // which will then set cookies.
      // We rely on the auth listener to route us after hydration, or we can force route:
      router.push('/'); 
    } catch (err: unknown) {
      console.error(err);
      if (err instanceof Error) {
        setError('Invalid email or password.');
      } else {
        setError('An unexpected error occurred.');
      }
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] w-full max-w-sm mx-auto px-4">
      <div className="w-full mb-8 text-center">
        <h1 className="text-3xl font-semibold text-slate-900 mb-2">Welcome Back</h1>
        <p className="text-slate-600">Log in to your account</p>
      </div>

      <GlassCard intensity="medium" className="w-full p-6">
        <form onSubmit={handleLogin} className="flex flex-col gap-4">
          {error && <div className="text-red-500 text-sm font-medium bg-red-50 p-3 rounded-lg">{error}</div>}
          
          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Email Address</label>
            <Input 
              type="email" 
              value={email} 
              onChange={(e) => setEmail(e.target.value)} 
              placeholder="you@example.com" 
              required 
              className="h-11 bg-white/60"
            />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Password</label>
            <Input 
              type="password" 
              value={password} 
              onChange={(e) => setPassword(e.target.value)} 
              placeholder="••••••••" 
              required 
              className="h-11 bg-white/60"
            />
          </div>

          <Button type="submit" disabled={isLoading} className="w-full h-11 mt-2 text-base rounded-xl">
            {isLoading ? 'Logging in...' : 'Log In'}
          </Button>
        </form>

        <div className="mt-6 text-center text-sm text-slate-500">
          Don&apos;t have an account?{' '}
          <Link href="/register" className="text-blue-600 font-medium hover:underline">
            Sign up
          </Link>
        </div>
      </GlassCard>
    </div>
  );
}
