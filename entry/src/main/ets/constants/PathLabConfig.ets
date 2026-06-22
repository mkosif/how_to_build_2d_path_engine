export const CANVAS_VP: number = 160;
export const ANCHOR_HIT_RADIUS_VP: number = 18;
export const ANCHOR_VISUAL_RADIUS_VP: number = 5;
export const CONTROL_POINT_RADIUS_VP: number = 2.5;
export const HEAD_CURSOR_RADIUS_VP: number = 4;

export const STROKE_WIDTH_VP: number = 3;
export const HIT_RECT_STROKE_WIDTH_VP: number = 1;

export const COLOR_BG_ARGB: number = 0xFF0A0A0F;
export const COLOR_PATH_ARGB: number = 0xFFFFE066;
export const COLOR_ANCHOR_ARGB: number = 0xFF38B6FF;
export const COLOR_CONTROL_ARGB: number = 0xFF6FA8FF;
export const COLOR_HEAD_ARGB: number = 0xFFFF6B6B;
export const COLOR_REGION_TINT_ARGB: number = 0x40FFFFFF;
export const COLOR_HIT_RECT_STROKE_ARGB: number = 0xA0FFE066;
export const COLOR_HIT_RECT_FILL_ARGB: number = 0x33FFE066;
export const COLOR_LATTICE_FRAME_ARGB: number = 0xFF6FA8FF;

export const DASH_MIN_PX: number = 4;
export const DASH_MAX_PX: number = 36;
export const CORNER_MIN_PX: number = 0;
export const CORNER_MAX_PX: number = 48;
export const SKETCH_DEV_MIN_PX: number = 1;
export const SKETCH_DEV_MAX_PX: number = 10;
export const ROTATION_MIN_DEG: number = -180;
export const ROTATION_MAX_DEG: number = 180;

export const HEAD_SPEED_PX_PER_SEC: number = 110;

export const LATTICE_FRAME_SIZE_PX: number = 30;
export const LATTICE_FRAME_BORDER_PX: number = 5;

export interface AnchorPoint {
  x: number;
  y: number;
}

export const DEFAULT_ANCHORS: AnchorPoint[] = [
  { x: 80, y: 28 },
  { x: 132, y: 64 },
  { x: 114, y: 130 },
  { x: 46, y: 130 },
  { x: 28, y: 64 }
];
