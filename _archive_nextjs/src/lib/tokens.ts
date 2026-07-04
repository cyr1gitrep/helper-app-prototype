// src/lib/tokens.ts

/**
 * HELPER MVP UI Design Tokens
 * 
 * Based on the "Liquid Glass" design system and official brand colors.
 */

export const colors = {
  // Brand Primary & Gradient
  brand: {
    skyBlue: '#0099FF', // Sky blue connecting color
    teal: '#00CC99',    // Vibrant teal trust color
    navy: '#001A3D',    // Premium dark text and logo color
  },

  // State colors
  status: {
    pending: {
      bg: 'rgba(254, 243, 199, 0.55)', // Light amber
      fg: '#92400E',
      border: 'rgba(245, 158, 11, 0.3)',
    },
    accepted: {
      bg: 'rgba(219, 234, 254, 0.55)', // Light blue
      fg: '#1E40AF',
      border: 'rgba(59, 130, 246, 0.3)',
    },
    in_progress: {
      bg: 'rgba(237, 233, 254, 0.55)', // Light purple
      fg: '#5B21B6',
      border: 'rgba(139, 92, 246, 0.3)',
    },
    completed: {
      bg: 'rgba(209, 250, 229, 0.55)', // Light green
      fg: '#065F46',
      border: 'rgba(16, 185, 129, 0.3)',
    },
    cancelled: {
      bg: 'rgba(254, 226, 226, 0.55)', // Light red
      fg: '#991B1B',
      border: 'rgba(239, 68, 68, 0.3)',
    },
    paid: {
      bg: 'rgba(209, 250, 229, 0.55)', // Light green/teal
      fg: '#065F46',
      border: 'rgba(16, 185, 129, 0.3)',
    },
  },

  // Base Neutrals
  neutral: {
    white: '#FFFFFF',
    slate50: '#F8FAFC',
    slate100: '#F1F5F9',
    slate200: '#E2E8F0',
    slate500: '#64748B',
    slate700: '#334155',
    slate900: '#0F172A',
  },
};

export const typography = {
  fontFamily: {
    display: 'var(--font-general-sans)', // Headlines
    body: 'var(--font-general-sans)',    // Body text
    mono: 'var(--font-jetbrains-mono)',  // Code/IDs
  },
};

export const glassPresets = {
  card: {
    background: 'rgba(255, 255, 255, 0.45)',
    backdropFilter: 'blur(16px) saturate(120%)',
    border: '1px solid rgba(255, 255, 255, 0.5)',
    boxShadow: '0 8px 32px 0 rgba(0, 26, 61, 0.04)',
  },
  modal: {
    background: 'rgba(255, 255, 255, 0.65)',
    backdropFilter: 'blur(24px) saturate(130%)',
    border: '1px solid rgba(255, 255, 255, 0.6)',
    boxShadow: '0 12px 40px 0 rgba(0, 26, 61, 0.08)',
  },
  nav: {
    background: 'rgba(255, 255, 255, 0.55)',
    backdropFilter: 'blur(20px) saturate(120%)',
    border: '1px solid rgba(255, 255, 255, 0.5)',
    boxShadow: '0 -4px 20px 0 rgba(0, 26, 61, 0.03)',
  },
};
