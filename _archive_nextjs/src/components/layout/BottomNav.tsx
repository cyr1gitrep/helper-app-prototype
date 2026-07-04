'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Home, Calendar, User, Briefcase, LayoutDashboard } from 'lucide-react';
import { GlassNav } from '../glass';

interface BottomNavProps {
  role?: 'customer' | 'helper';
}

export function BottomNav({ role = 'customer' }: BottomNavProps) {
  const pathname = usePathname();

  const customerLinks = [
    { href: '/customer', label: 'Home', icon: Home },
    { href: '/customer/bookings', label: 'Bookings', icon: Calendar },
    { href: '/customer/profile', label: 'Profile', icon: User },
  ];

  const helperLinks = [
    { href: '/helper', label: 'Dashboard', icon: LayoutDashboard },
    { href: '/helper/jobs', label: 'Jobs', icon: Briefcase },
    { href: '/helper/profile', label: 'Profile', icon: User },
  ];

  const links = role === 'helper' ? helperLinks : customerLinks;

  return (
    <GlassNav>
      {links.map((link) => {
        const Icon = link.icon;
        const isActive = pathname === link.href;

        return (
          <Link
            key={link.href}
            href={link.href}
            className={`flex flex-col items-center justify-center w-16 h-full transition-colors ${
              isActive ? 'text-blue-600' : 'text-slate-500 hover:text-slate-900'
            }`}
          >
            <Icon className={`w-5 h-5 mb-1 ${isActive ? 'stroke-[2.5px]' : ''}`} />
            <span className="text-[10px] font-medium">{link.label}</span>
          </Link>
        );
      })}
    </GlassNav>
  );
}
