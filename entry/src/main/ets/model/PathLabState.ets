import { AnchorPoint, CANVAS_VP, DEFAULT_ANCHORS } from '../constants/PathLabConfig';
import { ControlMode, EffectMode } from './EffectMode';

@Observed
export class PathLabState {
  anchors: AnchorPoint[];
  activeEffect: EffectMode;
  controlMode: ControlMode;
  dashLengthPx: number;
  cornerRadiusPx: number;
  sketchDevPx: number;
  rotationDeg: number;
  headPhasePx: number;
  traceOn: boolean;
  regionClipOn: boolean;
  draggingIndex: number;

  constructor() {
    this.anchors = DEFAULT_ANCHORS.map((p): AnchorPoint => {
      const cloned: AnchorPoint = { x: p.x, y: p.y };
      return cloned;
    });
    this.activeEffect = EffectMode.DASH;
    this.controlMode = ControlMode.EFFECT_PARAM;
    this.dashLengthPx = 18;
    this.cornerRadiusPx = 18;
    this.sketchDevPx = 3;
    this.rotationDeg = 0;
    this.headPhasePx = 0;
    this.traceOn = false;
    this.regionClipOn = false;
    this.draggingIndex = -1;
  }

  updateAnchor(index: number, x: number, y: number): void {
    if (index < 0 || index >= this.anchors.length) {
      return;
    }
    const clampedX: number = Math.max(0, Math.min(CANVAS_VP, x));
    const clampedY: number = Math.max(0, Math.min(CANVAS_VP, y));
    const next: AnchorPoint[] = this.anchors.slice();
    next[index] = { x: clampedX, y: clampedY };
    this.anchors = next;
  }
}
