import React from 'react';

interface StatusPillProps {
  status: 'active' | 'inactive' | 'pending' | 'verified';
}

export function StatusPill({ status }: StatusPillProps) {
  const styles = {
    active: 'bg-green-100 text-green-700 border-green-200',
    inactive: 'bg-slate-100 text-slate-700 border-slate-200',
    pending: 'bg-yellow-100 text-yellow-700 border-yellow-200',
    verified: 'bg-blue-100 text-blue-700 border-blue-200'
  };

  const labels = {
    active: 'Active',
    inactive: 'Inactive',
    pending: 'Pending',
    verified: 'Verified'
  };

  return (
    <span className={`px-2.5 py-0.5 rounded-full text-xs font-medium border ${styles[status]}`}>
      {labels[status]}
    </span>
  );
}
