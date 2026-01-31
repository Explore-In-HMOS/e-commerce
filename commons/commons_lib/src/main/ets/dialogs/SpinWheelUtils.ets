import { WheelSegment, LabelPosition } from './SpinWheelData';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';

export function getSegmentAnglesDegrees(segments: WheelSegment[]): number[] {
  const weights = segments.map(segment => Math.max(0.2, segment.weight));
  const total = weights.reduce((sum, value) => sum + value, 0);
  if (total === 0) {
    return segments.map(() => 360 / segments.length);
  }
  return weights.map(value => (value / total) * 360);
}

export function getSegmentCenterAngle(segments: WheelSegment[], index: number): number {
  const angles = getSegmentAnglesDegrees(segments);
  let start = -90;
  for (let i = 0; i < index; i++) {
    start += angles[i];
  }
  return start + (angles[index] / 2);
}

export function getLabelPosition(segments: WheelSegment[], index: number, wheelSize: number): LabelPosition {
  const angleDeg = getSegmentCenterAngle(segments, index);
  const radius = (wheelSize / 2) * 0.5;
  const rad = (angleDeg * Math.PI) / 180;
  const x = (wheelSize / 2) + Math.cos(rad) * radius;
  const y = (wheelSize / 2) + Math.sin(rad) * radius;
  return {
    x: x - 12,
    y: y - 8,
    rotation: 0
  };
}

export function getSegmentLabelText(segment: WheelSegment): string | Resource {
  if (segment.discountPercent > 0) {
    return `${segment.discountPercent}%`;
  }
  return segment.label;
}

function getRandomValue(): number {
  try {
    const random = cryptoFramework.createRandom();
    const randomBytes = random.generateRandomSync(4);
    const view = new DataView(randomBytes.data.buffer);
    const randomUint32 = view.getUint32(0, false);
    return randomUint32 / 4294967296;
  } catch (error) {
    console.error('Random generation error:', error);
    return 1;
  }
}

export function pickSegmentIndexByWeight(segments: WheelSegment[]): number {
  const weights = segments.map(segment => Math.max(0.2, segment.weight));
  const total = weights.reduce((sum, value) => sum + value, 0);
  const threshold = getRandomValue() * total;
  let cursor = 0;
  for (let i = 0; i < weights.length; i++) {
    cursor += weights[i];
    if (threshold <= cursor) {
      return i;
    }
  }
  return weights.length - 1;
}
