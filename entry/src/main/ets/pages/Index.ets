@Entry
@Component
struct Index {
  @State message: string = '2D Path Engine';

  build() {
    RelativeContainer() {
      Text(this.message)
        .id('pathEngineTitle')
        .fontSize($r('app.float.page_text_font_size'))
        .fontWeight(FontWeight.Bold)
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
        .onClick(() => {
          this.message = 'Ready';
        })
    }
    .height('100%')
    .width('100%')
  }
}
