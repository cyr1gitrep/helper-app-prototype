import { appRouter } from '@/server/trpc/router';
import { createCallerFactory } from '@/server/trpc/trpc';

const createCaller = createCallerFactory(appRouter);

export const serverTrpc = createCaller({
  req: new Request('http://localhost'),
  resHeaders: new Headers(),
});
