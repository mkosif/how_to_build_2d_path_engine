import {
  ArcSlider,
  ArcSliderLayoutOptions,
  ArcSliderOptions,
  ArcSliderPosition,
  ArcSliderValueOptions
} from '@kit.ArkUI';
import {
  CORNER_MAX_PX,
  CORNER_MIN_PX,
  DASH_MAX_PX,
  DASH_MIN_PX,
  ROTATION_MAX_DEG,
  ROTATION_MIN_DEG,
  SKETCH_DEV_MAX_PX,
  SKETCH_DEV_MIN_PX
} from '../constants/PathLabConfig';
import { ControlMode, EffectMode } from '../model/EffectMode';
import { PathLabState } from '../model/PathLabState';

interface EffectChip {
  id: EffectMode;
  label: string;
}

const EFFECT_CHIPS: EffectChip[] = [
  { id: EffectMode.DASH, label: 'Dash' },
  { id: EffectMode.CORNER, label: 'Corner' },
  { id: EffectMode.SKETCH, label: 'Sketch' },
  { id: EffectMode.COMPOSE, label: 'Compose' }
];

@Component
export struct ControlPanel {
  @ObjectLink state: PathLabState;

  build(): void {
    Column({ space: 3 }) {
      this.buildChipRow();
      this.buildToggleRow();
    }
    .width(180)
    .padding({ left: 6, right: 6, top: 4, bottom: 4 })
    .backgroundColor('#CC0A0A0F')
    .borderRadius(14)
  }

  @Builder
  buildChipRow(): void {
    Row({ space: 3 }) {
      ForEach(EFFECT_CHIPS, (chip: EffectChip): void => {
        Text(chip.label)
          .fontSize(9)
          .fontColor(this.state.activeEffect === chip.id ? '#0A0A0F' : '#FFFFFF')
          .backgroundColor(this.state.activeEffect === chip.id ? '#FFE066' : '#1A1A22')
          .borderRadius(8)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
          .onClick((): void => {
            this.state.activeEffect = chip.id;
            this.state.controlMode = ControlMode.EFFECT_PARAM;
          })
      }, (chip: EffectChip): string => `chip_${chip.id}`)
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
  }

  @Builder
  buildToggleRow(): void {
    Row({ space: 4 }) {
      this.buildToggleChip('Rotate', (): void => {
        this.state.controlMode = this.state.controlMode === ControlMode.ROTATION
          ? ControlMode.EFFECT_PARAM
          : ControlMode.ROTATION;
      });
      this.buildToggleChip('Trace', (): void => {
        this.state.traceOn = !this.state.traceOn;
      });
      this.buildToggleChip('Clip', (): void => {
        this.state.regionClipOn = !this.state.regionClipOn;
      });
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
  }

  @Builder
  buildToggleChip(label: string, action: () => void): void {
    Text(label)
      .fontSize(9)
      .fontColor(this.isToggleOn(label) ? '#0A0A0F' : '#FFFFFF')
      .backgroundColor(this.isToggleOn(label) ? '#38B6FF' : '#1A1A22')
      .borderRadius(8)
      .padding({ left: 5, right: 5, top: 2, bottom: 2 })
      .onClick(action)
  }

  private isToggleOn(label: string): boolean {
    if (label === 'Rotate') {
      return this.state.controlMode === ControlMode.ROTATION;
    }
    if (label === 'Trace') {
      return this.state.traceOn;
    }
    return this.state.regionClipOn;
  }
}

@Component
export struct PathLabArcSlider {
  @ObjectLink @Watch('syncOptions') state: PathLabState;
  private arcOptions: ArcSliderOptions = new ArcSliderOptions({});

  aboutToAppear(): void {
    this.arcOptions = new ArcSliderOptions({
      valueOptions: this.buildValueOptions(),
      layoutOptions: new ArcSliderLayoutOptions({
        position: ArcSliderPosition.RIGHT,
        reverse: false
      }),
      onChange: (progress: number): void => {
        this.applyScrub(progress);
      }
    });
  }

  build(): void {
    Stack() {
      ArcSlider({ options: this.arcOptions })
    }
    .width('100%')
    .height('100%')
  }

  syncOptions(): void {
    const opts: ArcSliderValueOptions | undefined = this.arcOptions.valueOptions;
    if (opts === undefined) {
      return;
    }
    opts.progress = this.readActiveValue();
    opts.min = this.readActiveMin();
    opts.max = this.readActiveMax();
  }

  private buildValueOptions(): ArcSliderValueOptions {
    return new ArcSliderValueOptions({
      progress: this.readActiveValue(),
      min: this.readActiveMin(),
      max: this.readActiveMax()
    });
  }

  private applyScrub(value: number): void {
    if (this.state.controlMode === ControlMode.ROTATION) {
      this.state.rotationDeg = value;
      return;
    }
    if (this.state.activeEffect === EffectMode.DASH) {
      this.state.dashLengthPx = value;
      return;
    }
    if (this.state.activeEffect === EffectMode.SKETCH) {
      this.state.sketchDevPx = value;
      return;
    }
    this.state.cornerRadiusPx = value;
  }

  private readActiveValue(): number {
    if (this.state.controlMode === ControlMode.ROTATION) {
      return this.state.rotationDeg;
    }
    if (this.state.activeEffect === EffectMode.DASH) {
      return this.state.dashLengthPx;
    }
    if (this.state.activeEffect === EffectMode.SKETCH) {
      return this.state.sketchDevPx;
    }
    return this.state.cornerRadiusPx;
  }

  private readActiveMin(): number {
    if (this.state.controlMode === ControlMode.ROTATION) {
      return ROTATION_MIN_DEG;
    }
    if (this.state.activeEffect === EffectMode.DASH) {
      return DASH_MIN_PX;
    }
    if (this.state.activeEffect === EffectMode.SKETCH) {
      return SKETCH_DEV_MIN_PX;
    }
    return CORNER_MIN_PX;
  }

  private readActiveMax(): number {
    if (this.state.controlMode === ControlMode.ROTATION) {
      return ROTATION_MAX_DEG;
    }
    if (this.state.activeEffect === EffectMode.DASH) {
      return DASH_MAX_PX;
    }
    if (this.state.activeEffect === EffectMode.SKETCH) {
      return SKETCH_DEV_MAX_PX;
    }
    return CORNER_MAX_PX;
  }
}
