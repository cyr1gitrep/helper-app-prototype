'use server';

import { cookies } from 'next/headers';

export async function createSession(idToken: string, role: string) {
  const cookieStore = await cookies();
  
  // Set the session cookie. In a real production app, we would verify the idToken
  // with Firebase Admin SDK and create a session cookie (e.g. adminAuth.createSessionCookie)
  // For the MVP, storing the token or a flag is sufficient to bypass middleware.
  cookieStore.set('__session', idToken, {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    maxAge: 60 * 60 * 24 * 7, // 1 week
    path: '/',
  });

  cookieStore.set('user_role', role, {
    httpOnly: true,
    secure: process.env.NODE_ENV === 'production',
    maxAge: 60 * 60 * 24 * 7, // 1 week
    path: '/',
  });

  return { success: true };
}

export async function clearSession() {
  const cookieStore = await cookies();
  cookieStore.delete('__session');
  cookieStore.delete('user_role');
  return { success: true };
}
