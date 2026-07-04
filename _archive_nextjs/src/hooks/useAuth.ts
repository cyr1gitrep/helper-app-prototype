import { useEffect } from "react";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { auth, db } from "@/lib/firebase/client";
import { useAuthStore } from "@/store/auth";
import { createSession, clearSession } from "@/app/actions/auth";
/**
 * useAuth hook registers auth listeners and synchronizes user profiles 
 * and roles from Firestore.
 */
export function useAuth() {
  const { setUser, clearUser, uid, role, email, displayName, isVerified } = useAuthStore();

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (firebaseUser) => {
      if (firebaseUser) {
        setUser({
          uid: firebaseUser.uid,
          email: firebaseUser.email,
          displayName: firebaseUser.displayName,
        });

        try {
          // Fetch user role
          const userDoc = await getDoc(doc(db, "users", firebaseUser.uid));
          let currentRole = "customer";
          if (userDoc.exists()) {
            const userData = userDoc.data();
            currentRole = userData.role || "customer";
            setUser({
              role: currentRole as "customer" | "helper" | "admin",
            });

            // Fetch helper verification if role is helper
            if (currentRole === "helper") {
              const helperDoc = await getDoc(doc(db, "helpers", firebaseUser.uid));
              if (helperDoc.exists()) {
                setUser({
                  isVerified: helperDoc.data().isVerified || false,
                });
              }
            }
          }
          
          // Sync with cookies for middleware via Server Action
          const token = await firebaseUser.getIdToken();
          await createSession(token, currentRole);
        } catch (error) {
          console.error("Error synchronizing profile roles:", error);
        }
      } else {
        clearUser();
        await clearSession();
      }
    });

    return () => unsubscribe();
  }, [setUser, clearUser]);

  return { uid, role, email, displayName, isVerified, isAuthenticated: !!uid };
}
