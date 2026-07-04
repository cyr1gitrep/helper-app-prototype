import { router, publicProcedure } from '../trpc';

export const userRouter = router({
  me: publicProcedure.query(() => {
    return null;
  }),
});
