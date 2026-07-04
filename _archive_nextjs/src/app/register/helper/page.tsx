'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { createUserWithEmailAndPassword, updateProfile } from 'firebase/auth';
import { doc, setDoc } from 'firebase/firestore';
import { ref, uploadBytes, getDownloadURL } from 'firebase/storage';
import { auth, db, storage } from '@/lib/firebase/client';
import { GlassCard } from '@/components/glass';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';

export default function HelperRegistrationPage() {
  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    phone: '',
    address: '',
    password: '',
  });
  const [govIdFile, setGovIdFile] = useState<File | null>(null);
  const [selfieFile, setSelfieFile] = useState<File | null>(null);
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const router = useRouter();

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData((prev) => ({ ...prev, [e.target.name]: e.target.value }));
  };

  const handleRegister = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!govIdFile || !selfieFile) {
      setError('Both Government ID and Selfie uploads are required.');
      return;
    }

    setIsLoading(true);
    setError('');

    try {
      // 1. Create Auth User
      const userCredential = await createUserWithEmailAndPassword(auth, formData.email, formData.password);
      const user = userCredential.user;

      // 2. Update Auth Profile
      await updateProfile(user, { displayName: formData.fullName });

      // 3. Upload Documents to Firebase Storage
      const govIdRef = ref(storage, `helpers/${user.uid}/gov_id_${govIdFile.name}`);
      const selfieRef = ref(storage, `helpers/${user.uid}/selfie_${selfieFile.name}`);
      
      await uploadBytes(govIdRef, govIdFile);
      await uploadBytes(selfieRef, selfieFile);

      const govIdUrl = await getDownloadURL(govIdRef);
      const selfieUrl = await getDownloadURL(selfieRef);

      // 4. Create Firestore Documents
      // User doc
      await setDoc(doc(db, 'users', user.uid), {
        uid: user.uid,
        email: formData.email,
        fullName: formData.fullName,
        phone: formData.phone,
        address: formData.address,
        role: 'helper',
        createdAt: new Date().toISOString(),
      });

      // Helper specific doc
      await setDoc(doc(db, 'helpers', user.uid), {
        uid: user.uid,
        govIdUrl,
        selfieUrl,
        status: 'pending', // Pending manual verification
        isVerified: false,
        createdAt: new Date().toISOString(),
      });

      // Navigate to helper dashboard (middleware/hooks will handle session syncing)
      router.push('/helper/dashboard');
    } catch (err: unknown) {
      console.error(err);
      if (err instanceof Error) {
        setError(err.message || 'Failed to register helper account.');
      } else {
        setError('Failed to register helper account.');
      }
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] w-full max-w-sm mx-auto px-4 py-8">
      <div className="w-full mb-6 text-center">
        <h1 className="text-3xl font-semibold text-slate-900 mb-2">Become a Helper</h1>
        <p className="text-slate-600">Offer your skills and earn</p>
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

          <hr className="my-2 border-slate-200" />

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Upload Government ID</label>
            <Input 
              type="file" 
              accept="image/*,.pdf" 
              onChange={(e) => setGovIdFile(e.target.files?.[0] || null)} 
              required 
              className="bg-white/60 file:bg-slate-100 file:border-0 file:rounded-md file:px-3 file:py-1 file:mr-3 file:text-sm file:font-medium hover:file:bg-slate-200 cursor-pointer pt-2"
            />
          </div>

          <div className="flex flex-col gap-2">
            <label className="text-sm font-medium text-slate-700">Upload Selfie (For verification)</label>
            <Input 
              type="file" 
              accept="image/*" 
              capture="user"
              onChange={(e) => setSelfieFile(e.target.files?.[0] || null)} 
              required 
              className="bg-white/60 file:bg-slate-100 file:border-0 file:rounded-md file:px-3 file:py-1 file:mr-3 file:text-sm file:font-medium hover:file:bg-slate-200 cursor-pointer pt-2"
            />
          </div>

          <Button type="submit" disabled={isLoading} className="w-full h-11 mt-4 text-base rounded-xl">
            {isLoading ? 'Uploading & Registering...' : 'Submit Registration'}
          </Button>
        </form>
      </GlassCard>
    </div>
  );
}
