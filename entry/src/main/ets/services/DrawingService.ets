import { drawing } from '@kit.ArkGraphics2D';
import {
  DASH_MAX_PX,
  DASH_MIN_PX
} from '../constants/PathLabConfig';
import { EffectMode } from '../model/EffectMode';

const MIN_CORNER_RADIUS_PX: number = 0.5;

export function buildPathEffect(
  mode: EffectMode,
  dashLengthPx: number,
  cornerRadiusPx: number,
  sketchDevPx: number
): drawing.PathEffect | null {
  if (mode === EffectMode.NONE) {
    return null;
  }
  if (mode === EffectMode.DASH) {
    return makeDash(dashLengthPx);
  }
  if (mode === EffectMode.CORNER) {
    return makeCorner(cornerRadiusPx);
  }
  if (mode === EffectMode.SKETCH) {
    return drawing.PathEffect.createDiscretePathEffect(6, Math.max(0.5, sketchDevPx));
  }
  if (mode === EffectMode.COMPOSE) {
    const dash: drawing.PathEffect = makeDash(dashLengthPx);
    const corner: drawing.PathEffect | null = makeCorner(cornerRadiusPx);
    if (corner === null) {
      return dash;
    }
    return drawing.PathEffect.createComposePathEffect(dash, corner);
  }
  return null;
}

function makeDash(lengthPx: number): drawing.PathEffect {
  const clamped: number = Math.max(DASH_MIN_PX, Math.min(DASH_MAX_PX, lengthPx));
  const gap: number = Math.max(2, clamped * 0.6);
  const intervals: number[] = [clamped, gap];
  return drawing.PathEffect.createDashPathEffect(intervals, 0);
}

function makeCorner(radiusPx: number): drawing.PathEffect | null {
  if (radiusPx < MIN_CORNER_RADIUS_PX) {
    return null;
  }
  return drawing.PathEffect.createCornerPathEffect(radiusPx);
}

export function makeStrokePen(
  colorArgb: number,
  strokeWidthPx: number,
  effect: drawing.PathEffect | null
): drawing.Pen {
  const pen: drawing.Pen = new drawing.Pen();
  pen.setColor(colorArgb);
  pen.setStrokeWidth(strokeWidthPx);
  pen.setAntiAlias(true);
  pen.setCapStyle(drawing.CapStyle.ROUND_CAP);
  pen.setJoinStyle(drawing.JoinStyle.ROUND_JOIN);
  if (effect !== null) {
    pen.setPathEffect(effect);
  }
  return pen;
}

export function makeFillBrush(colorArgb: number): drawing.Brush {
  const brush: drawing.Brush = new drawing.Brush();
  brush.setColor(colorArgb);
  brush.setAntiAlias(true);
  return brush;
}
