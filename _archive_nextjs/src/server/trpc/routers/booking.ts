import { router, publicProcedure } from '../trpc';
import { z } from 'zod';
import { adminDb } from '@/lib/firebase/admin';

export const bookingRouter = router({
  createBooking: publicProcedure
    .input(z.object({
      customerId: z.string(),
      helperId: z.string(),
      title: z.string(),
      description: z.string(),
      location: z.string(),
      dateTime: z.string(),
      estimatedDuration: z.number(),
      initialPriceOffer: z.number(),
      downpayment: z.number(),
    }))
    .mutation(async ({ input }) => {
      const bookingRef = adminDb.collection('bookings').doc();
      const now = new Date().toISOString();
      
      const bookingData = {
        id: bookingRef.id,
        ...input,
        status: 'pending',
        paymentStatus: 'downpayment_pending', // In MVP M2, this is mocked as paid during form
        createdAt: now,
      };

      await bookingRef.set(bookingData);

      // Add initial status log
      await bookingRef.collection('statusLog').add({
        status: 'pending',
        title: 'Booking Requested',
        description: 'You have requested this booking. Waiting for helper to accept.',
        timestamp: now,
      });

      return { bookingId: bookingRef.id };
    }),

  listCustomerBookings: publicProcedure
    .input(z.object({ customerId: z.string() }))
    .query(async ({ input }) => {
      const snap = await adminDb.collection('bookings')
        .where('customerId', '==', input.customerId)
        .orderBy('createdAt', 'desc')
        .get();
        
      return snap.docs.map(doc => doc.data());
    }),

  listHelperBookings: publicProcedure
    .input(z.object({ helperId: z.string() }))
    .query(async ({ input }) => {
      const snap = await adminDb.collection('bookings')
        .where('helperId', '==', input.helperId)
        .orderBy('createdAt', 'desc')
        .get();
        
      return snap.docs.map(doc => doc.data());
    }),

  getBooking: publicProcedure
    .input(z.object({ bookingId: z.string() }))
    .query(async ({ input }) => {
      const snap = await adminDb.collection('bookings').doc(input.bookingId).get();
      if (!snap.exists) {
        throw new Error('Booking not found');
      }
      return snap.data();
    }),

  updateBookingStatus: publicProcedure
    .input(z.object({
      bookingId: z.string(),
      status: z.string(),
      title: z.string(),
      description: z.string(),
    }))
    .mutation(async ({ input }) => {
      const bookingRef = adminDb.collection('bookings').doc(input.bookingId);
      const now = new Date().toISOString();

      await bookingRef.update({
        status: input.status,
        updatedAt: now,
      });

      await bookingRef.collection('statusLog').add({
        status: input.status,
        title: input.title,
        description: input.description,
        timestamp: now,
      });

      return { success: true };
    }),
});
