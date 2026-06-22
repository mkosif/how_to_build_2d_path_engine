import { ControlPanel, PathLabArcSlider } from '../components/ControlPanel';
import { PathLabCanvas } from '../components/PathLabCanvas';
import { CANVAS_VP, COLOR_BG_ARGB } from '../constants/PathLabConfig';
import { stepUsesArcSlider } from '../model/LessonStep';
import { PathLabState } from '../model/PathLabState';

@Entry
@Component
struct Index {
  private pathStack: NavPathStack = new NavPathStack();
  @State state: PathLabState = new PathLabState();

  build(): void {
    Navigation(this.pathStack) {
      Stack() {
        PathLabCanvas({ state: this.state })
          .width(CANVAS_VP)
          .height(CANVAS_VP)

        if (stepUsesArcSlider(this.state.lessonStep)) {
          PathLabArcSlider({ state: this.state })
        }

        Column() {
          ControlPanel({ state: this.state })
            .margin({ bottom: 18 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.End)
        .alignItems(HorizontalAlign.Center)
        .hitTestBehavior(HitTestMode.Transparent)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
      .backgroundColor(this.toHex(COLOR_BG_ARGB))
    }
    .hideTitleBar(true)
    .hideToolBar(true)
    .hideBackButton(true)
    .mode(NavigationMode.Stack)
  }

  private toHex(argb: number): string {
    const a: number = (argb >>> 24) & 0xFF;
    const r: number = (argb >>> 16) & 0xFF;
    const g: number = (argb >>> 8) & 0xFF;
    const b: number = argb & 0xFF;
    const aHex: string = a.toString(16).padStart(2, '0');
    const rHex: string = r.toString(16).padStart(2, '0');
    const gHex: string = g.toString(16).padStart(2, '0');
    const bHex: string = b.toString(16).padStart(2, '0');
    return `#${aHex}${rHex}${gHex}${bHex}`;
  }
}
