'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { createUserWithEmailAndPassword, updateProfile } from 'firebase/auth';
import { doc, setDoc } from 'firebase/firestore';
import { auth, db } from '@/lib/firebase/client';
import { GlassCard } from '@/components/glass';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';

export default function CustomerRegistrationPage() {
  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    phone: '',
    address: '',
    password: '',
  });
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const router = useRouter();

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: e.target.value }));
  };

  const handleRegister = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    setError('');

    try {
      // 1. Create Auth User
      const userCredential = await createUserWithEmailAndPassword(auth, formData.email, formData.password);
      const user = userCredential.user;

      // 2. Update Auth Profile
      await updateProfile(user, { displayName: formData.fullName });

      // 3. Create Firestore Document
      await setDoc(doc(db, 'users', user.uid), {
        uid: user.uid,
        email: formData.email,
        fullName: formData.fullName,
        phone: formData.phone,
        address: formData.address,
        role: 'customer',
        createdAt: new Date().toISOString(),
      });

      // The useAuth hook will trigger onAuthStateChanged, calling the server action 
      // to set the cookie, and then we redirect.
      router.push('/customer/home');
    } catch (err: unknown) {
      console.error(err);
      if (err instanceof Error) {
        setError(err.message || 'Failed to register account.');
      } else {
        setError('Failed to register account.');
      }
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] w-full max-w-sm mx-auto px-4 py-8">
      <div className="w-full mb-6 text-center">
        <h1 className="text-3xl font-semibold text-slate-900 mb-2">Customer Sign Up</h1>
        <p className="text-slate-600">Create your account to request help</p>
      </div>

      <GlassCard intensity="medium" className="w-full p-6">
        <form onSubmit={handleRegister} className="flex flex-col gap-4">
          {error && <div className="text-red-500 text-sm font-medium bg-red-50 p-3 rounded-lg">{error}</div>}
          
          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Full Name</label>
            <Input name="fullName" value={formData.fullName} onChange={handleChange} required className="h-11 bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Email Address</label>
            <Input type="email" name="email" value={formData.email} onChange={handleChange} required className="h-11 bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Phone Number</label>
            <Input type="tel" name="phone" value={formData.phone} onChange={handleChange} required className="h-11 bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Detailed Residence Address</label>
            <Input name="address" value={formData.address} onChange={handleChange} required className="h-11 bg-white/60" />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Password</label>
            <Input type="password" name="password" value={formData.password} onChange={handleChange} required className="h-11 bg-white/60" />
          </div>

          <Button type="submit" disabled={isLoading} className="w-full h-11 mt-4 text-base rounded-xl">
            {isLoading ? 'Creating account...' : 'Create Account'}
          </Button>
        </form>
      </GlassCard>
    </div>
  );
}
