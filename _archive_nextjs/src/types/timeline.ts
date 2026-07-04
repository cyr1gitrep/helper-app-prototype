export type TimelineEntryStatus = 'pending' | 'accepted' | 'started' | 'completed' | 'cancelled' | 'payment_processed';

export interface TimelineEntry {
  id: string;
  title: string;
  description?: string;
  status: TimelineEntryStatus;
  timestamp: string;
  metadata?: Record<string, unknown>;
}
