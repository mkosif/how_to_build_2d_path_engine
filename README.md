# How To Build 2D Path Engine

**How To Build 2D Path Engine** is a HarmonyOS wearable codelab that turns the round watch display into a tiny
2D path laboratory. Drag the anchors, swap PathEffect modes, rotate the path with a Matrix, clip with a Region,
and inspect the raw path commands with PathIterator — all in a single screen.

# Preview

<div align="center">
  <img src="./screenshots/preview_1.png" width="25%" alt="Path construction preview" />
  <img src="./screenshots/preview_2.png" width="25%" alt="ArcSlider parameter preview" />
  <img src="./screenshots/preview_3.png" width="25%" alt="Region clip preview" />
</div>

# Use Cases

- **Editable paths:** Drag five anchors on the round display; a closed cubic-Bezier path (Catmull-Rom interpolation) follows the touch input live.
- **Stroke effects:** Toggle dash, corner, sketch, and compose modes to see how each PathEffect reshapes the same stroke.
- **Path inspection:** Read the path commands with PathIterator and render anchor and control point overlays.
- **Transform and clip:** Rotate the path with a Matrix and clip the right half through a Region derived from the path.
- **High-quality trace:** Overlay an optional reference target rendered through SamplingOptions with linear filtering.

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS SDK 6.0.1(21)
- **Tools**: DevEco Studio NEXT
- **Libraries**:
  - `@kit.ArkGraphics2D` — `drawing.Path`, `PathEffect`, `PathIterator`, `Matrix`, `Region`, `RectUtils`, `SamplingOptions`, `displaySync`
  - `@kit.ArkUI` — `RenderNode`, `FrameNode`, `NodeController`, `DrawContext`
  - `@kit.ImageKit` — `image.PixelMap`

# Directory Structure

```text
entry/src/main/ets/
├── components/
│   ├── ControlPanel.ets           # Effect chips, scrub slider, toggle row
│   └── PathLabCanvas.ets          # NodeContainer host + touch + displaySync loop
├── constants/
│   └── PathLabConfig.ets          # Layout, palette, parameter ranges, default anchors
├── entryability/
│   └── EntryAbility.ets
├── entrybackupability/
│   └── EntryBackupAbility.ets
├── model/
│   ├── EffectMode.ets             # EffectMode / ControlMode enums
│   └── PathLabState.ets           # @Observed editor state
├── pages/
│   └── Index.ets                  # Navigation host hosting the lab directly
├── render/
│   ├── PathLabRenderNode.ets      # RenderNode subclass; all drawing.* logic
│   └── RenderCache.ets            # Reusable drawing objects for the render loop
├── services/
│   ├── DrawingService.ets         # Pen, Brush, PathEffect factories
│   ├── MatrixController.ets       # 3x3 Matrix builders
│   └── RegionHelper.ets           # Region from path intersection
└── utils/
    ├── PathCache.ets              # Editable path and length cache
    ├── PathFactory.ets            # Editable Bezier path + trace target
    └── TraceBitmap.ets            # Procedural PixelMap for SamplingOptions demo
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5
- DevEco Studio Simulator

# License

**How To Build 2D Path Engine** is distributed under the terms of the MIT License.

See the [LICENSE](/LICENSE) for more information.
