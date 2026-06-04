import { drawing } from '@kit.ArkGraphics2D';

export function buildPathRightRegion(
  path: drawing.Path,
  widthPx: number,
  heightPx: number
): drawing.Region {
  const bounds: drawing.Region = new drawing.Region(0, 0, widthPx, heightPx);
  const pathRegion: drawing.Region = new drawing.Region();
  pathRegion.setPath(path, bounds);
  pathRegion.op(buildRightHalfRegion(widthPx, heightPx), drawing.RegionOp.INTERSECT);
  return pathRegion;
}

export function buildRightHalfRegion(widthPx: number, heightPx: number): drawing.Region {
  return new drawing.Region(
    Math.floor(widthPx / 2),
    0,
    widthPx,
    heightPx
  );
}
