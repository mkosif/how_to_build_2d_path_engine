# How To Build 2D Path Engine

**How To Build 2D Path Engine** is a HarmonyOS wearable codelab that walks through seven ArkGraphics2D modules
on a single round screen. Each step focuses on one module, shows a compact step indicator, and lets the user
feel its effect on the same editable path.

# Preview

<div align="center">
  <img src="./screenshots/preview_1.png" width="25%" alt="Step 1 PathEffect" />
  <img src="./screenshots/preview_2.png" width="25%" alt="Step 3 Matrix rotation" />
  <img src="./screenshots/preview_3.png" width="25%" alt="Step 6 Sampling comparison" />
</div>

# Use Cases

- **Step 1 — PathEffect**
  - Try: Tap a chip (`Dash`, `Corner`, `Sketch`, `Compose`) and scrub the ArcSlider.
  - Observe: The same path keeps its geometry, but the stroke style changes.
  - API used: `drawing.PathEffect.createDashPathEffect`, `createCornerPathEffect`, `createDiscretePathEffect`,
    `createComposePathEffect`.
- **Step 2 — PathIterator**
  - Try: Stay on the step and watch the overlay.
  - Observe: Large blue dots mark cubic endpoints; small dots mark cubic control handles.
  - API used: `drawing.PathIterator.next(buffer)` with `PathIteratorVerb` switching on `MOVE`, `CUBIC`, `CLOSE`.
- **Step 3 — Matrix**
  - Try: Rotate the ArcSlider on the right edge.
  - Observe: The whole path rotates around the canvas center while the step indicator stays out of the way.
  - API used: `drawing.Matrix.setRotation(deg, cx, cy)` plus `canvas.concatMatrix(matrix)`.
- **Step 4 — Region**
  - Try: Move to the Region step.
  - Observe: A tinted right-half region appears and the stroke is clipped to it.
  - API used: `drawing.Region.setPath(path, bounds)`, `Region.op(...)`, `canvas.clipRegion(region, ClipOp.INTERSECT)`.
- **Step 5 — RectUtils**
  - Try: Drag a yellow hit rectangle around any anchor.
  - Observe: The dragged anchor fills its hit rectangle while it follows the finger.
  - API used: `drawing.RectUtils.contains(rect, x, y)`.
- **Step 6 — SamplingOptions**
  - Try: Move to the Sampling step.
  - Observe: The same trace bitmap is drawn on both halves of the canvas — the left half uses `NEAREST`, the
    right half uses `LINEAR`. The filter difference is visible in the rings.
  - API used: `new drawing.SamplingOptions(drawing.FilterMode.FILTER_MODE_NEAREST)`,
    `new drawing.SamplingOptions(drawing.FilterMode.FILTER_MODE_LINEAR)`,
    `canvas.drawImageRect(bitmap, dst, samplingOptions)`.
- **Step 7 — Lattice**
  - Try: Move to the Lattice step.
  - Observe: A small 30×30 frame bitmap is stretched across the canvas; the four corners keep their original
    size while the edges stretch.
  - API used: `drawing.Lattice.createImageLattice(xDivs, yDivs, 2, 2)`,
    `canvas.drawImageLattice(bitmap, lattice, dstRect, FilterMode.FILTER_MODE_NEAREST)`.

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS SDK 6.0.1(21)
- **Tools**: DevEco Studio NEXT
- **Libraries**:
  - `@kit.ArkGraphics2D` — `drawing.Path`, `PathEffect`, `PathIterator`, `Matrix`, `Region`, `RectUtils`,
    `SamplingOptions`, `Lattice`, `displaySync`
  - `@kit.ArkUI` — `RenderNode`, `FrameNode`, `NodeController`, `DrawContext`, `ArcSlider`
  - `@kit.ImageKit` — `image.PixelMap`

# Directory Structure

```text
entry/src/main/ets/
├── components/
│   ├── ControlPanel.ets           # Compact step pager, effect chips, ArcSlider
│   └── PathLabCanvas.ets          # NodeContainer host, drag gesture, displaySync loop
├── constants/
│   └── PathLabConfig.ets          # Layout, palette, parameter ranges, default anchors
├── entryability/
│   └── EntryAbility.ets
├── entrybackupability/
│   └── EntryBackupAbility.ets
├── model/
│   ├── EffectMode.ets             # Dash / Corner / Sketch / Compose
│   ├── LessonStep.ets             # Seven codelab steps and helpers
│   └── PathLabState.ets           # Observed editor state
├── pages/
│   └── Index.ets                  # Navigation host and Stack overlay layout
├── render/
│   ├── PathLabRenderNode.ets      # RenderNode subclass; step-based draw flow
│   └── RenderCache.ets            # Cached pens, brushes, sampling, regions
├── services/
│   ├── DrawingService.ets         # Pen, Brush, PathEffect factories
│   ├── MatrixController.ets       # Rotation builder and inverse mapping
│   └── RegionHelper.ets           # Path region and right-half clip
└── utils/
    ├── LatticeFrame.ets           # Frame PixelMap and Lattice for Step 7
    ├── PathCache.ets              # Memoized editable path and length
    ├── PathFactory.ets            # Catmull-Rom cubic path through anchors
    └── TraceBitmap.ets            # Procedural target bitmap for Steps 6 and 7
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5
- DevEco Studio Simulator

# License

**How To Build 2D Path Engine** is distributed under the terms of the MIT License.

See the [LICENSE](/LICENSE) for more information.
