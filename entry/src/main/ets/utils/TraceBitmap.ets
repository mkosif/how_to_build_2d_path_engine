import { image } from '@kit.ImageKit';

const TRACE_TEXTURE_SIZE: number = 64;
const RING_COUNT: number = 4;
const CROSSHAIR_HALF_WIDTH: number = 1;

export function createTraceBitmap(): image.PixelMap {
  const size: number = TRACE_TEXTURE_SIZE;
  const bytes: number = size * size * 4;
  const buffer: ArrayBuffer = new ArrayBuffer(bytes);
  const pixels: Uint8Array = new Uint8Array(buffer);
  const center: number = (size - 1) / 2;
  const maxRadius: number = center;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const dx: number = x - center;
      const dy: number = y - center;
      const dist: number = Math.sqrt(dx * dx + dy * dy);
      const alpha: number = computeTargetAlpha(dist, maxRadius, dx, dy);
      const offset: number = (y * size + x) * 4;
      pixels[offset] = 255;
      pixels[offset + 1] = 224;
      pixels[offset + 2] = 102;
      pixels[offset + 3] = alpha;
    }
  }
  const options: image.InitializationOptions = {
    size: { width: size, height: size },
    pixelFormat: image.PixelMapFormat.RGBA_8888,
    editable: false
  };
  return image.createPixelMapSync(buffer, options);
}

function computeTargetAlpha(dist: number, maxRadius: number, dx: number, dy: number): number {
  if (dist > maxRadius) {
    return 0;
  }
  const ringStep: number = maxRadius / RING_COUNT;
  const distanceToNearestRing: number = Math.abs((dist % ringStep) - ringStep / 2);
  const ringStrength: number = Math.max(0, 1 - distanceToNearestRing / 1.2);
  const onCrosshair: boolean =
    Math.abs(dx) <= CROSSHAIR_HALF_WIDTH || Math.abs(dy) <= CROSSHAIR_HALF_WIDTH;
  const crosshairStrength: number = onCrosshair ? 0.6 : 0;
  const combined: number = Math.min(1, ringStrength * 0.55 + crosshairStrength);
  return Math.floor(180 * combined);
}
