
import { AtomicServiceItem, LaunchStyle } from '../model/ServiceModel';

@Component
export struct ServiceCard {
  item: AtomicServiceItem = new AtomicServiceItem('', '', '', '', '', '', LaunchStyle.HALF_SCREEN);
  onCardClick: (item: AtomicServiceItem) => void = () => {};
  @State pressed: boolean = false;

  private styleLabel(): string {
    switch (this.item.launchStyle) {
      case LaunchStyle.FULL_SCREEN: return 'Full';
      case LaunchStyle.HALF_SCREEN: return 'Quick';
      case LaunchStyle.WEB: return 'Web';
      default: return '';
    }
  }

  private badgeColor(): Resource {
    switch (this.item.launchStyle) {
      case LaunchStyle.FULL_SCREEN: return $r('app.color.badge_full');
      case LaunchStyle.WEB: return $r('app.color.badge_web');
      case LaunchStyle.HALF_SCREEN:
      default: return $r('app.color.badge_half');
    }
  }

  build() {
    Row({ space: 10 }) {
      Image(this.item.icon)
        .width(34)
        .height(34)
        .borderRadius(17)
        .backgroundColor(this.badgeColor())
        .padding(6)

      Column({ space: 2 }) {
        Text(this.item.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.item.description)
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(this.styleLabel())
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.badge_text'))
        .padding({ left: 7, right: 7, top: 3, bottom: 3 })
        .backgroundColor(this.badgeColor())
        .borderRadius(9)
    }
    .width('100%')
    .constraintSize({ minHeight: 56 })
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .borderRadius(18)
    .backgroundColor(this.pressed ? $r('app.color.card_pressed') : $r('app.color.card_background'))
    .animation({ duration: 120, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
    .onClick(() => this.onCardClick(this.item))
  }
}
