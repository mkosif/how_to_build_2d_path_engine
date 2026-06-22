import { drawing } from '@kit.ArkGraphics2D';
import { image } from '@kit.ImageKit';
import {
  COLOR_LATTICE_FRAME_ARGB,
  LATTICE_FRAME_BORDER_PX,
  LATTICE_FRAME_SIZE_PX
} from '../constants/PathLabConfig';

export function createLatticeFrameBitmap(): image.PixelMap {
  const size: number = LATTICE_FRAME_SIZE_PX;
  const border: number = LATTICE_FRAME_BORDER_PX;
  const bytes: number = size * size * 4;
  const buffer: ArrayBuffer = new ArrayBuffer(bytes);
  const pixels: Uint8Array = new Uint8Array(buffer);
  const r: number = (COLOR_LATTICE_FRAME_ARGB >>> 16) & 0xFF;
  const g: number = (COLOR_LATTICE_FRAME_ARGB >>> 8) & 0xFF;
  const b: number = COLOR_LATTICE_FRAME_ARGB & 0xFF;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const onBorder: boolean =
        x < border || x >= size - border || y < border || y >= size - border;
      const offset: number = (y * size + x) * 4;
      pixels[offset] = r;
      pixels[offset + 1] = g;
      pixels[offset + 2] = b;
      pixels[offset + 3] = onBorder ? 230 : 0;
    }
  }
  const options: image.InitializationOptions = {
    size: { width: size, height: size },
    pixelFormat: image.PixelMapFormat.RGBA_8888,
    editable: false
  };
  return image.createPixelMapSync(buffer, options);
}

export function createLatticeFrameLattice(): drawing.Lattice {
  const border: number = LATTICE_FRAME_BORDER_PX;
  const size: number = LATTICE_FRAME_SIZE_PX;
  const xDivs: number[] = [border, size - border];
  const yDivs: number[] = [border, size - border];
  return drawing.Lattice.createImageLattice(xDivs, yDivs, 2, 2);
}
