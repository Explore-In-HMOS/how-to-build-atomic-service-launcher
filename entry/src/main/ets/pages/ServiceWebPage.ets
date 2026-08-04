import { AtomicServiceWeb, AtomicServiceWebController } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ServiceFrame } from '../components/ServiceFrame';

const TAG: string = 'WearServiceHub';

export class WebParams {
  url: string;
  name: string;

  constructor(url: string, name: string) {
    this.url = url;
    this.name = name;
  }
}

@Component
export struct ServiceWebDestination {
  @Consume('navStack') navStack: NavPathStack;
  @State pageTitle: string = 'Web Service';
  @State targetUrl: string = 'Your web page';
  @State loading: boolean = true;
  @State controller: AtomicServiceWebController = new AtomicServiceWebController();

  build() {
    NavDestination() {
      ServiceFrame({ frameTitle: this.pageTitle, showTitle: true }) {
        Column() {
          if (this.loading) {
            LoadingProgress()
              .width(24)
              .height(24)
              .margin({ top: 8 })
          }
          AtomicServiceWeb({
            src: this.targetUrl,
            controller: this.controller,
            onPageBegin: () => {
              this.loading = true;
            },
            onPageEnd: () => {
              this.loading = false;
              hilog.info(0x0000, TAG, 'AtomicServiceWeb loaded: %{public}s', this.targetUrl);
            },
            onErrorReceive: (e) => {
              this.loading = false;
              hilog.error(0x0000, TAG, 'AtomicServiceWeb error: %{public}s', JSON.stringify(e));
            }
          })
            .layoutWeight(1)
            .width('100%')
            .restoreId(3)

          Button('Back to Hub')
            .fontSize(12)
            .height(30)
            .margin({ top: 6 })
            .onClick(() => {
              this.navStack.pop();
            })
        }
        .width('100%')
        .height('100%')
      }
    }
    .hideTitleBar(true)
    .onReady((ctx: NavDestinationContext) => {
      const params = ctx.pathInfo.param as WebParams | undefined;
      if (params !== undefined) {
        this.targetUrl = params.url.length > 0 ? params.url : this.targetUrl;
        this.pageTitle = params.name.length > 0 ? params.name : this.pageTitle;
      }
    })
  }
}
