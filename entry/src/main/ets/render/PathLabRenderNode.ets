import { drawing, common2D } from '@kit.ArkGraphics2D';
import { image } from '@kit.ImageKit';
import { RenderNode, DrawContext } from '@kit.ArkUI';
import {
  ANCHOR_VISUAL_RADIUS_VP,
  CANVAS_VP,
  CONTROL_POINT_RADIUS_VP,
  HEAD_CURSOR_RADIUS_VP
} from '../constants/PathLabConfig';
import { PathLabState } from '../model/PathLabState';
import { PathCache } from '../utils/PathCache';
import { RenderCache } from './RenderCache';

export class PathLabRenderNode extends RenderNode {
  private readonly state: PathLabState;
  private readonly densityPx: number;
  private readonly pathCache: PathCache;
  private readonly renderCache: RenderCache = new RenderCache();
  private traceBitmap: image.PixelMap | null = null;

  constructor(state: PathLabState, densityPx: number, pathCache: PathCache) {
    super();
    this.state = state;
    this.densityPx = densityPx;
    this.pathCache = pathCache;
  }

  setTraceBitmap(bitmap: image.PixelMap | null): void {
    this.traceBitmap = bitmap;
    this.invalidate();
  }

  draw(context: DrawContext): void {
    const canvas: drawing.Canvas = context.canvas;
    const state: PathLabState = this.state;
    const pivot: number = CANVAS_VP / 2;

    canvas.save();
    canvas.scale(this.densityPx, this.densityPx);
    this.drawTraceBackground(canvas, state);
    canvas.concatMatrix(this.renderCache.getRotation(state.rotationDeg, pivot));

    const editablePath: drawing.Path = this.pathCache.getPath(state.anchors);

    if (state.regionClipOn) {
      this.applyRegionTintAndClip(canvas, editablePath, state.anchors);
    }

    this.drawEditableStroke(canvas, editablePath, state);
    this.drawIteratorOverlay(canvas, editablePath);
    this.drawHeadCursor(canvas, editablePath, state.headPhasePx);
    canvas.restore();
  }

  private drawTraceBackground(canvas: drawing.Canvas, state: PathLabState): void {
    if (!state.traceOn || this.traceBitmap === null) {
      return;
    }
    const dst: common2D.Rect = { left: 0, top: 0, right: CANVAS_VP, bottom: CANVAS_VP };
    canvas.drawImageRect(this.traceBitmap, dst, this.renderCache.sampling);
  }

  private applyRegionTintAndClip(
    canvas: drawing.Canvas,
    path: drawing.Path,
    anchors: common2D.Point[]
  ): void {
    const region: drawing.Region = this.renderCache.getPathRightRegion(path, anchors, CANVAS_VP);
    canvas.attachBrush(this.renderCache.tintBrush);
    canvas.drawRegion(region);
    canvas.detachBrush();
    const canvasSizePx: number = CANVAS_VP * this.densityPx;
    canvas.clipRegion(this.renderCache.getRightHalfClip(canvasSizePx), drawing.ClipOp.INTERSECT);
  }

  private drawEditableStroke(
    canvas: drawing.Canvas,
    path: drawing.Path,
    state: PathLabState
  ): void {
    const pen: drawing.Pen = this.renderCache.getStrokePen(
      state.activeEffect,
      state.dashLengthPx,
      state.cornerRadiusPx,
      state.sketchDevPx
    );
    canvas.attachPen(pen);
    canvas.drawPath(path);
    canvas.detachPen();
  }

  private drawIteratorOverlay(canvas: drawing.Canvas, path: drawing.Path): void {
    const iterator: drawing.PathIterator = new drawing.PathIterator(path);
    const buf: common2D.Point[] = this.renderCache.iteratorBuffer;
    const anchorBrush: drawing.Brush = this.renderCache.anchorBrush;
    const controlBrush: drawing.Brush = this.renderCache.controlBrush;
    while (iterator.hasNext()) {
      const verb: drawing.PathIteratorVerb = iterator.next(buf);
      if (verb === drawing.PathIteratorVerb.DONE) {
        break;
      }
      this.drawVerbPoints(canvas, verb, buf, anchorBrush, controlBrush);
    }
  }

  private drawVerbPoints(
    canvas: drawing.Canvas,
    verb: drawing.PathIteratorVerb,
    buf: common2D.Point[],
    anchorBrush: drawing.Brush,
    controlBrush: drawing.Brush
  ): void {
    if (verb === drawing.PathIteratorVerb.MOVE) {
      this.fillDot(canvas, anchorBrush, buf[0], ANCHOR_VISUAL_RADIUS_VP);
      return;
    }
    if (verb === drawing.PathIteratorVerb.LINE) {
      this.fillDot(canvas, anchorBrush, buf[1], ANCHOR_VISUAL_RADIUS_VP);
      return;
    }
    if (verb === drawing.PathIteratorVerb.QUAD || verb === drawing.PathIteratorVerb.CONIC) {
      this.fillDot(canvas, controlBrush, buf[1], CONTROL_POINT_RADIUS_VP);
      this.fillDot(canvas, anchorBrush, buf[2], ANCHOR_VISUAL_RADIUS_VP);
      return;
    }
    if (verb === drawing.PathIteratorVerb.CUBIC) {
      this.fillDot(canvas, controlBrush, buf[1], CONTROL_POINT_RADIUS_VP);
      this.fillDot(canvas, controlBrush, buf[2], CONTROL_POINT_RADIUS_VP);
      this.fillDot(canvas, anchorBrush, buf[3], ANCHOR_VISUAL_RADIUS_VP);
    }
  }

  private fillDot(
    canvas: drawing.Canvas,
    brush: drawing.Brush,
    point: common2D.Point,
    radius: number
  ): void {
    canvas.attachBrush(brush);
    canvas.drawCircle(point.x, point.y, radius);
    canvas.detachBrush();
  }

  private drawHeadCursor(canvas: drawing.Canvas, path: drawing.Path, phase: number): void {
    const position: common2D.Point = { x: 0, y: 0 };
    const tangent: common2D.Point = { x: 1, y: 0 };
    const ok: boolean = path.getPositionAndTangent(true, phase, position, tangent);
    if (!ok) {
      return;
    }
    canvas.attachBrush(this.renderCache.headBrush);
    canvas.drawCircle(position.x, position.y, HEAD_CURSOR_RADIUS_VP);
    canvas.detachBrush();
  }
}
