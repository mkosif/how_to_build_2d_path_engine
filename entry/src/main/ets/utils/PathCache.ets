import { drawing } from '@kit.ArkGraphics2D';
import { AnchorPoint } from '../constants/PathLabConfig';
import { buildEditablePath } from './PathFactory';

export class PathCache {
  private lastAnchorsRef: AnchorPoint[] | null = null;
  private cachedPath: drawing.Path | null = null;
  private cachedLength: number = 0;

  getPath(anchors: AnchorPoint[]): drawing.Path {
    this.refresh(anchors);
    return this.cachedPath as drawing.Path;
  }

  getLength(anchors: AnchorPoint[]): number {
    this.refresh(anchors);
    return this.cachedLength;
  }

  private refresh(anchors: AnchorPoint[]): void {
    if (this.lastAnchorsRef === anchors && this.cachedPath !== null) {
      return;
    }
    const path: drawing.Path = buildEditablePath(anchors);
    this.cachedPath = path;
    this.cachedLength = path.getLength(true);
    this.lastAnchorsRef = anchors;
  }
}
