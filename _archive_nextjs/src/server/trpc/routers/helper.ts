import { router, publicProcedure } from '../trpc';
import { z } from 'zod';
import { adminDb } from '@/lib/firebase/admin';

export const helperRouter = router({
  listByCategory: publicProcedure
    .input(z.object({ categoryId: z.string() }))
    .query(async () => {
      // For MVP, we don't have categories specifically arrayed in helper doc yet,
      // but we will just fetch all helpers for now or assume all helpers do everything in MVP
      // unless we want to filter by category.
      // Let's just fetch all 'helper' users for now to guarantee they show up.
      const usersSnap = await adminDb.collection('users').where('role', '==', 'helper').get();
      const helpers: Record<string, unknown>[] = [];
      
      for (const doc of usersSnap.docs) {
        const userData = doc.data();
        const helperSnap = await adminDb.collection('helpers').doc(doc.id).get();
        if (helperSnap.exists) {
          helpers.push({
            uid: doc.id,
            fullName: userData.fullName,
            email: userData.email,
            ...helperSnap.data(),
            // Mocking a rating and hourly rate for the UI
            rating: 4.8,
            hourlyRate: 25,
            completedJobs: 12
          });
        }
      }
      return helpers;
    }),

  getProfile: publicProcedure
    .input(z.object({ helperId: z.string() }))
    .query(async ({ input }) => {
      const userSnap = await adminDb.collection('users').doc(input.helperId).get();
      const helperSnap = await adminDb.collection('helpers').doc(input.helperId).get();
      
      if (!userSnap.exists || !helperSnap.exists) {
        throw new Error('Helper not found');
      }

      return {
        uid: userSnap.id,
        fullName: userSnap.data()?.fullName,
        email: userSnap.data()?.email,
        ...helperSnap.data(),
        rating: 4.8,
        hourlyRate: helperSnap.data()?.hourlyRate || 25,
        completedJobs: 12,
        bio: helperSnap.data()?.bio || 'Professional and reliable helper ready to tackle your everyday wins. Experienced in multiple categories.',
        selfieUrl: helperSnap.data()?.selfieUrl,
        isVerified: helperSnap.data()?.isVerified,
        createdAt: userSnap.data()?.createdAt || new Date().toISOString(),
      };
    }),

  updateProfile: publicProcedure
    .input(z.object({
      helperId: z.string(),
      bio: z.string(),
      hourlyRate: z.number(),
    }))
    .mutation(async ({ input }) => {
      await adminDb.collection('helpers').doc(input.helperId).update({
        bio: input.bio,
        hourlyRate: input.hourlyRate,
      });
      return { success: true };
    }),
});
