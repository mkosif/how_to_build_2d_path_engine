import { FrameNode, NodeController, RenderNode, UIContext } from '@kit.ArkUI';
import { common2D, displaySync, drawing } from '@kit.ArkGraphics2D';
import { image } from '@kit.ImageKit';
import {
  ANCHOR_HIT_RADIUS_VP,
  AnchorPoint,
  CANVAS_VP,
  HEAD_SPEED_PX_PER_SEC
} from '../constants/PathLabConfig';
import { PathLabState } from '../model/PathLabState';
import { PathLabRenderNode } from '../render/PathLabRenderNode';
import {
  buildRotation,
  inverseMapPoint
} from '../services/MatrixController';
import { PathCache } from '../utils/PathCache';
import {
  createLatticeFrameBitmap,
  createLatticeFrameLattice
} from '../utils/LatticeFrame';
import { createTraceBitmap } from '../utils/TraceBitmap';

const NANOS_PER_SECOND: number = 1_000_000_000;

class PathLabNodeController extends NodeController {
  private readonly state: PathLabState;
  private readonly densityPx: number;
  private readonly cache: PathCache;
  private readonly traceBitmap: image.PixelMap;
  private readonly latticeBitmap: image.PixelMap;
  private readonly latticeInstance: drawing.Lattice;
  private rootNode: FrameNode | null = null;
  private renderNode: PathLabRenderNode | null = null;

  constructor(
    state: PathLabState,
    densityPx: number,
    cache: PathCache,
    traceBitmap: image.PixelMap,
    latticeBitmap: image.PixelMap,
    latticeInstance: drawing.Lattice
  ) {
    super();
    this.state = state;
    this.densityPx = densityPx;
    this.cache = cache;
    this.traceBitmap = traceBitmap;
    this.latticeBitmap = latticeBitmap;
    this.latticeInstance = latticeInstance;
  }

  makeNode(uiContext: UIContext): FrameNode | null {
    const node: FrameNode = new FrameNode(uiContext);
    const renderRoot: RenderNode | null = node.getRenderNode();
    if (renderRoot === null) {
      this.rootNode = node;
      return node;
    }
    const drawingNode: PathLabRenderNode = new PathLabRenderNode(
      this.state,
      this.densityPx,
      this.cache
    );
    drawingNode.frame = { x: 0, y: 0, width: CANVAS_VP, height: CANVAS_VP };
    drawingNode.setTraceBitmap(this.traceBitmap);
    drawingNode.setLatticeResources(this.latticeBitmap, this.latticeInstance);
    renderRoot.appendChild(drawingNode);
    this.renderNode = drawingNode;
    this.rootNode = node;
    return node;
  }

  invalidate(): void {
    if (this.renderNode !== null) {
      this.renderNode.invalidate();
    }
  }
}

@Component
export struct PathLabCanvas {
  @ObjectLink state: PathLabState;
  private controller: PathLabNodeController | null = null;
  private cache: PathCache = new PathCache();
  private sync: displaySync.DisplaySync | null = null;
  private traceBitmap: image.PixelMap | null = null;
  private latticeBitmap: image.PixelMap | null = null;
  private lastFrameNs: number = 0;
  private densityPx: number = 1;
  private readonly onFrameBound: (info: displaySync.IntervalInfo) => void =
    (info: displaySync.IntervalInfo): void => {
      this.onFrame(info);
    };

  aboutToAppear(): void {
    this.densityPx = this.getUIContext().vp2px(1);
    const trace: image.PixelMap = createTraceBitmap();
    const lattice: image.PixelMap = createLatticeFrameBitmap();
    const latticeInstance: drawing.Lattice = createLatticeFrameLattice();
    this.traceBitmap = trace;
    this.latticeBitmap = lattice;
    this.controller = new PathLabNodeController(
      this.state,
      this.densityPx,
      this.cache,
      trace,
      lattice,
      latticeInstance
    );
    this.startFrameLoop();
  }

  aboutToDisappear(): void {
    this.stopFrameLoop();
    this.releaseBitmaps();
  }

  build(): void {
    Stack() {
      NodeContainer(this.controller)
        .width(CANVAS_VP)
        .height(CANVAS_VP)
    }
    .width(CANVAS_VP)
    .height(CANVAS_VP)
    .hitTestBehavior(HitTestMode.Block)
    .priorityGesture(
      PanGesture({ fingers: 1, distance: 1 })
        .onActionStart((event: GestureEvent): void => {
          this.handlePanStart(event);
        })
        .onActionUpdate((event: GestureEvent): void => {
          this.handlePanUpdate(event);
        })
        .onActionEnd((): void => {
          this.handlePanEnd();
        })
        .onActionCancel((): void => {
          this.handlePanEnd();
        })
    )
  }

  private startFrameLoop(): void {
    this.lastFrameNs = 0;
    const sync: displaySync.DisplaySync = displaySync.create();
    sync.on('frame', this.onFrameBound);
    sync.start();
    this.sync = sync;
  }

  private stopFrameLoop(): void {
    if (this.sync === null) {
      return;
    }
    this.sync.stop();
    this.sync.off('frame', this.onFrameBound);
    this.sync = null;
    this.lastFrameNs = 0;
  }

  private releaseBitmaps(): void {
    if (this.traceBitmap !== null) {
      this.traceBitmap.release();
      this.traceBitmap = null;
    }
    if (this.latticeBitmap !== null) {
      this.latticeBitmap.release();
      this.latticeBitmap = null;
    }
  }

  private onFrame(info: displaySync.IntervalInfo): void {
    const nowNs: number = info.timestamp;
    if (this.lastFrameNs === 0) {
      this.lastFrameNs = nowNs;
      return;
    }
    const deltaSec: number = (nowNs - this.lastFrameNs) / NANOS_PER_SECOND;
    this.lastFrameNs = nowNs;
    const advance: number = HEAD_SPEED_PX_PER_SEC * deltaSec;
    const total: number = this.cache.getLength(this.state.anchors);
    if (total <= 0) {
      return;
    }
    this.state.headPhasePx = (this.state.headPhasePx + advance) % total;
    if (this.controller !== null) {
      this.controller.invalidate();
    }
  }

  private handlePanStart(event: GestureEvent): void {
    const local: common2D.Point | null = this.fingerToLocal(event);
    if (local === null) {
      return;
    }
    const index: number = this.findAnchorHit(local.x, local.y, ANCHOR_HIT_RADIUS_VP);
    this.state.draggingIndex = index;
    if (index >= 0) {
      this.state.updateAnchor(index, local.x, local.y);
      if (this.controller !== null) {
        this.controller.invalidate();
      }
    }
  }

  private handlePanUpdate(event: GestureEvent): void {
    if (this.state.draggingIndex < 0) {
      return;
    }
    const local: common2D.Point | null = this.fingerToLocal(event);
    if (local === null) {
      return;
    }
    this.state.updateAnchor(this.state.draggingIndex, local.x, local.y);
    if (this.controller !== null) {
      this.controller.invalidate();
    }
  }

  private handlePanEnd(): void {
    this.state.draggingIndex = -1;
  }

  private fingerToLocal(event: GestureEvent): common2D.Point | null {
    if (event.fingerList.length === 0) {
      return null;
    }
    const finger: FingerInfo = event.fingerList[0];
    const pivot: number = CANVAS_VP / 2;
    const rotation: drawing.Matrix = buildRotation(this.state.rotationDeg, pivot, pivot);
    return inverseMapPoint(rotation, finger.localX, finger.localY);
  }

  private findAnchorHit(x: number, y: number, radiusVp: number): number {
    const anchors: AnchorPoint[] = this.state.anchors;
    for (let i = 0; i < anchors.length; i++) {
      const rect: common2D.Rect = {
        left: anchors[i].x - radiusVp,
        top: anchors[i].y - radiusVp,
        right: anchors[i].x + radiusVp,
        bottom: anchors[i].y + radiusVp
      };
      if (drawing.RectUtils.contains(rect, x, y)) {
        return i;
      }
    }
    return -1;
  }
}
