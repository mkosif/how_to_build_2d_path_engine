import { drawing } from '@kit.ArkGraphics2D';
import { AnchorPoint } from '../constants/PathLabConfig';

const CATMULL_ROM_TENSION: number = 6;

export function buildEditablePath(anchors: AnchorPoint[]): drawing.Path {
  const path: drawing.Path = new drawing.Path();
  const n: number = anchors.length;
  if (n < 2) {
    return path;
  }
  path.moveTo(anchors[0].x, anchors[0].y);
  for (let i = 0; i < n; i++) {
    const pPrev: AnchorPoint = anchors[(i - 1 + n) % n];
    const pStart: AnchorPoint = anchors[i];
    const pEnd: AnchorPoint = anchors[(i + 1) % n];
    const pNext: AnchorPoint = anchors[(i + 2) % n];
    const c1x: number = pStart.x + (pEnd.x - pPrev.x) / CATMULL_ROM_TENSION;
    const c1y: number = pStart.y + (pEnd.y - pPrev.y) / CATMULL_ROM_TENSION;
    const c2x: number = pEnd.x - (pNext.x - pStart.x) / CATMULL_ROM_TENSION;
    const c2y: number = pEnd.y - (pNext.y - pStart.y) / CATMULL_ROM_TENSION;
    path.cubicTo(c1x, c1y, c2x, c2y, pEnd.x, pEnd.y);
  }
  path.close();
  return path;
}

export function buildTraceTarget(cx: number, cy: number, outerR: number, innerR: number): drawing.Path {
  const path: drawing.Path = new drawing.Path();
  const points: number = 10;
  for (let i = 0; i < points; i++) {
    const isOuter: boolean = (i % 2) === 0;
    const r: number = isOuter ? outerR : innerR;
    const angle: number = (Math.PI * 2 * i) / points - Math.PI / 2;
    const x: number = cx + r * Math.cos(angle);
    const y: number = cy + r * Math.sin(angle);
    if (i === 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}
