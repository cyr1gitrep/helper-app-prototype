import { router } from "./trpc";
import { bookingRouter } from "./routers/booking";
import { helperRouter } from "./routers/helper";
import { userRouter } from "./routers/user";
import { reviewRouter } from "./routers/review";

export const appRouter = router({
  booking: bookingRouter,
  helper: helperRouter,
  user: userRouter,
  review: reviewRouter,
});

export type AppRouter = typeof appRouter;
