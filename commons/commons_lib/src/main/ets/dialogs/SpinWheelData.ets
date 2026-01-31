export interface WheelSegment {
  label: string | Resource;
  color: string;
  value: string;
  discountPercent: number;
  description: string;
  weight: number;
}

export interface ConfettiPiece {
  x: number;
  y: number;
  size: number;
  color: string;
}

export interface SavedPromoCode {
  code: string;
  discountPercent: number;
  description: string;
}

export interface RGBColor {
  r: number;
  g: number;
  b: number;
}

export interface LabelPosition {
  x: number;
  y: number;
  rotation: number;
}

export interface DotPosition {
  x: number;
  y: number;
}

export const DEFAULT_CONFETTI_PIECES: ConfettiPiece[] = [
  { x: 10, y: 0, size: 8, color: '#F97316' },
  { x: 40, y: 20, size: 6, color: '#22C55E' },
  { x: 80, y: 10, size: 7, color: '#3B82F6' },
  { x: 120, y: 0, size: 8, color: '#A855F7' },
  { x: 160, y: 15, size: 6, color: '#F59E0B' },
  { x: 180, y: 5, size: 7, color: '#EF4444' },
  { x: 20, y: 50, size: 5, color: '#10B981' },
  { x: 70, y: 40, size: 5, color: '#F97316' },
  { x: 140, y: 50, size: 5, color: '#6366F1' }
];

export const DEFAULT_SEGMENTS: WheelSegment[] = [
  {
    label: '10%',
    color: '#FF6B6B',
    value: 'SAVE10',
    discountPercent: 10,
    description: '10% off your order',
    weight: 1
  },
  {
    label: '5%',
    color: '#4ECDC4',
    value: 'SAVE5',
    discountPercent: 5,
    description: '5% off your order',
    weight: 0.9
  },
  {
    label: '15%',
    color: '#3498DB',
    value: 'SAVE15',
    discountPercent: 15,
    description: '15% off your order',
    weight: 1.4
  },
  {
    label: 'Free Ship',
    color: '#27AE60',
    value: 'FREESHIP',
    discountPercent: 0,
    description: 'Free shipping',
    weight: 1.1
  },
  {
    label: '20%',
    color: '#F1C40F',
    value: 'SAVE20',
    discountPercent: 20,
    description: '20% off your order',
    weight: 1.6
  },
  {
    label: '7%',
    color: '#9B59B6',
    value: 'SAVE7',
    discountPercent: 7,
    description: '7% off your order',
    weight: 0.9
  },
  {
    label: '25%',
    color: '#E67E22',
    value: 'SAVE25',
    discountPercent: 25,
    description: '25% off your order',
    weight: 1.3
  },
  {
    label: 'Try Again',
    color: '#34495E',
    value: '',
    discountPercent: 0,
    description: '',
    weight: 0.8
  }
];
