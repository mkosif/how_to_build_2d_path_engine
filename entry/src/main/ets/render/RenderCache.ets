import { drawing, common2D } from '@kit.ArkGraphics2D';
import {
  AnchorPoint,
  COLOR_ANCHOR_ARGB,
  COLOR_CONTROL_ARGB,
  COLOR_HEAD_ARGB,
  COLOR_HIT_RECT_FILL_ARGB,
  COLOR_HIT_RECT_STROKE_ARGB,
  COLOR_PATH_ARGB,
  COLOR_REGION_TINT_ARGB,
  HIT_RECT_STROKE_WIDTH_VP,
  STROKE_WIDTH_VP
} from '../constants/PathLabConfig';
import { EffectMode } from '../model/EffectMode';
import {
  buildPathEffect,
  makeFillBrush,
  makeStrokePen
} from '../services/DrawingService';
import { buildRotation } from '../services/MatrixController';
import {
  buildPathRightRegion,
  buildRightHalfRegion
} from '../services/RegionHelper';

export class RenderCache {
  readonly linearSampling: drawing.SamplingOptions =
    new drawing.SamplingOptions(drawing.FilterMode.FILTER_MODE_LINEAR);
  readonly nearestSampling: drawing.SamplingOptions =
    new drawing.SamplingOptions(drawing.FilterMode.FILTER_MODE_NEAREST);
  readonly anchorBrush: drawing.Brush = makeFillBrush(COLOR_ANCHOR_ARGB);
  readonly controlBrush: drawing.Brush = makeFillBrush(COLOR_CONTROL_ARGB);
  readonly headBrush: drawing.Brush = makeFillBrush(COLOR_HEAD_ARGB);
  readonly tintBrush: drawing.Brush = makeFillBrush(COLOR_REGION_TINT_ARGB);
  readonly hitRectStrokePen: drawing.Pen =
    makeStrokePen(COLOR_HIT_RECT_STROKE_ARGB, HIT_RECT_STROKE_WIDTH_VP, null);
  readonly hitRectFillBrush: drawing.Brush = makeFillBrush(COLOR_HIT_RECT_FILL_ARGB);
  readonly iteratorBuffer: common2D.Point[] = [
    { x: 0, y: 0 },
    { x: 0, y: 0 },
    { x: 0, y: 0 },
    { x: 0, y: 0 }
  ];

  private penKey: string = '';
  private penInstance: drawing.Pen | null = null;

  private rotationKey: number = Number.NaN;
  private rotationInstance: drawing.Matrix | null = null;

  private regionAnchorsRef: AnchorPoint[] | null = null;
  private regionPath: drawing.Path | null = null;
  private regionInstance: drawing.Region | null = null;
  private clipSizeVp: number = Number.NaN;
  private clipInstance: drawing.Region | null = null;

  getStrokePen(
    mode: EffectMode,
    dashLengthPx: number,
    cornerRadiusPx: number,
    sketchDevPx: number
  ): drawing.Pen {
    const key: string = `${mode}|${dashLengthPx}|${cornerRadiusPx}|${sketchDevPx}`;
    if (this.penKey === key && this.penInstance !== null) {
      return this.penInstance;
    }
    const effect: drawing.PathEffect | null =
      buildPathEffect(mode, dashLengthPx, cornerRadiusPx, sketchDevPx);
    this.penInstance = makeStrokePen(COLOR_PATH_ARGB, STROKE_WIDTH_VP, effect);
    this.penKey = key;
    return this.penInstance;
  }

  getRotation(degree: number, pivot: number): drawing.Matrix {
    if (this.rotationKey === degree && this.rotationInstance !== null) {
      return this.rotationInstance;
    }
    this.rotationInstance = buildRotation(degree, pivot, pivot);
    this.rotationKey = degree;
    return this.rotationInstance;
  }

  getPathRightRegion(path: drawing.Path, anchors: AnchorPoint[], sizeVp: number): drawing.Region {
    if (
      this.regionAnchorsRef === anchors &&
      this.regionPath === path &&
      this.regionInstance !== null
    ) {
      return this.regionInstance;
    }
    this.regionInstance = buildPathRightRegion(path, sizeVp, sizeVp);
    this.regionAnchorsRef = anchors;
    this.regionPath = path;
    return this.regionInstance;
  }

  getRightHalfClip(sizeVp: number): drawing.Region {
    if (this.clipSizeVp === sizeVp && this.clipInstance !== null) {
      return this.clipInstance;
    }
    this.clipInstance = buildRightHalfRegion(sizeVp, sizeVp);
    this.clipSizeVp = sizeVp;
    return this.clipInstance;
  }
}
