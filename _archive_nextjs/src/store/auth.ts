import { create } from "zustand";

interface UserState {
  uid: string | null;
  email: string | null;
  displayName: string | null;
  role: "customer" | "helper" | "admin" | null;
  isVerified: boolean;
  setUser: (user: Partial<UserState>) => void;
  clearUser: () => void;
}

/**
 * Zustand store to persist and access authenticated user context
 * across the HELPER application.
 */
export const useAuthStore = create<UserState>((set) => ({
  uid: null,
  email: null,
  displayName: null,
  role: null,
  isVerified: false,
  setUser: (user) => set((state) => ({ ...state, ...user })),
  clearUser: () => set({ uid: null, email: null, displayName: null, role: null, isVerified: false }),
}));
