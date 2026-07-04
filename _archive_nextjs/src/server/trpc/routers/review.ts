import { router, publicProcedure } from '../trpc';

export const reviewRouter = router({
  getByHelper: publicProcedure.query(() => {
    return [];
  }),
});
