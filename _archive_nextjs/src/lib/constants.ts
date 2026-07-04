import { 
  Palette, 
  Calculator, 
  Hammer, 
  MonitorSmartphone, 
  HandHeart, 
  Sparkles, 
  Zap, 
  Truck, 
  Dog 
} from 'lucide-react';

export const SERVICE_CATEGORIES = [
  { id: 'graphics', name: 'Graphics', icon: Palette, color: 'text-pink-500', bg: 'bg-pink-100' },
  { id: 'accounting', name: 'Accounting', icon: Calculator, color: 'text-green-500', bg: 'bg-green-100' },
  { id: 'carpentry', name: 'Carpentry', icon: Hammer, color: 'text-amber-600', bg: 'bg-amber-100' },
  { id: 'tech-support', name: 'Tech Support', icon: MonitorSmartphone, color: 'text-blue-500', bg: 'bg-blue-100' },
  { id: 'assistance', name: 'Assistance', icon: HandHeart, color: 'text-rose-500', bg: 'bg-rose-100' },
  { id: 'cleaning', name: 'Cleaning', icon: Sparkles, color: 'text-teal-500', bg: 'bg-teal-100' },
  { id: 'electrical', name: 'Electrical', icon: Zap, color: 'text-yellow-500', bg: 'bg-yellow-100' },
  { id: 'moving', name: 'Moving', icon: Truck, color: 'text-indigo-500', bg: 'bg-indigo-100' },
  { id: 'pet-care', name: 'Pet Care', icon: Dog, color: 'text-orange-500', bg: 'bg-orange-100' },
];
