import { drawing, common2D } from '@kit.ArkGraphics2D';

export function buildRotation(degree: number, pivotX: number, pivotY: number): drawing.Matrix {
  const matrix: drawing.Matrix = new drawing.Matrix();
  matrix.setRotation(degree, pivotX, pivotY);
  return matrix;
}

export function inverseMapPoint(
  matrix: drawing.Matrix,
  x: number,
  y: number
): common2D.Point | null {
  const inverse: drawing.Matrix = new drawing.Matrix();
  const ok: Boolean = matrix.invert(inverse);
  if (!ok.valueOf()) {
    return null;
  }
  const src: common2D.Point[] = [{ x, y }];
  const mapped: common2D.Point[] = inverse.mapPoints(src);
  if (mapped.length === 0) {
    return null;
  }
  return mapped[0];
}
