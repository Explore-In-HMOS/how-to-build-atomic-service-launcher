
@Component
export struct ServiceFrame {
  frameTitle: string = '';
  subtitle: string = '';
  showTitle: boolean = true;
  @BuilderParam frameContent: () => void = this.emptyBuilder;

  @Builder
  emptyBuilder() {
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column() {
        if (this.showTitle && this.frameTitle.length > 0) {
          Column({ space: 1 }) {
            Text(this.frameTitle)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            if (this.subtitle.length > 0) {
              Text(this.subtitle)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
            }
          }
          .alignItems(HorizontalAlign.Center)
          .margin({ top: 8, bottom: 6 })
        }
        this.frameContent()
      }
      .width('100%')
      .height('100%')
      .padding({ left: 14, right: 14, top: 6, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.frame_background'))
  }
}
