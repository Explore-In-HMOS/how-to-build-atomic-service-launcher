import { AtomicServiceSearch, SearchParams } from '@kit.ArkUI';
import { AtomicServiceBar, Frame } from '@kit.ArkUI';
import { FullScreenLaunchComponent } from '@kit.ArkUI';
import { HalfScreenLaunchComponent } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ServiceFrame } from '../components/ServiceFrame';
import { ServiceCard } from '../components/ServiceCard';
import { ServiceWebDestination, WebParams } from './ServiceWebPage';
import { AtomicServiceItem, LaunchStyle, HubState, HubStatePatch, getServiceCatalog } from '../model/ServiceModel';

const TAG: string = 'WearServiceHub';
const ALL_CATEGORY: string = 'All';

@Entry
@Component
struct Index {
  @State services: AtomicServiceItem[] = getServiceCatalog();
  @State keyword: string = '';
  @State selectedCategory: string = ALL_CATEGORY;
  @State barHeight: number = 0;
  @State fullLaunchItem: AtomicServiceItem | null = null;
  @State halfLaunchItem: AtomicServiceItem | null = null;
  @State showContinuationBanner: boolean = false;
  @StorageLink('hubState') hubState: HubState = {
    searchKeyword: '', selectedServiceId: '', lastLaunchMode: 'none', scrollOffset: 0
  };
  @StorageProp('isContinuation') isContinuation: boolean = false;
  @Provide('navStack') navStack: NavPathStack = new NavPathStack();
  private listScroller: Scroller = new Scroller();

  aboutToAppear(): void {
    const bar: AtomicServiceBar | undefined = this.getUIContext().getAtomicServiceBar();
    if (bar !== undefined) {
      try {
        const rect: Frame = bar.getBarRect();
        this.barHeight = rect.y + rect.height;
      } catch (e) {
        this.barHeight = 0;
      }
    } else {
      this.barHeight = 0;
    }

    if (this.isContinuation) {
      this.keyword = this.hubState.searchKeyword;
      this.showContinuationBanner = true;
      hilog.info(0x0000, TAG, 'Continuation: restored keyword "%{public}s"', this.keyword);
    }
  }

  private getCategories(): string[] {
    const cats: string[] = [ALL_CATEGORY];
    this.services.forEach((s: AtomicServiceItem) => {
      if (!cats.includes(s.category)) {
        cats.push(s.category);
      }
    });
    return cats;
  }

  private getFiltered(): AtomicServiceItem[] {
    let result: AtomicServiceItem[] = this.services;
    if (this.selectedCategory !== ALL_CATEGORY) {
      result = result.filter((s: AtomicServiceItem) => s.category === this.selectedCategory);
    }
    const k = this.keyword.trim().toLowerCase();
    if (k.length > 0) {
      result = result.filter((s: AtomicServiceItem) =>
        s.name.toLowerCase().includes(k) ||
        s.category.toLowerCase().includes(k) ||
        s.description.toLowerCase().includes(k));
    }
    return result;
  }

  private syncState(patch: HubStatePatch): void {
    const next: HubState = {
      searchKeyword: patch.searchKeyword ?? this.hubState.searchKeyword,
      selectedServiceId: patch.selectedServiceId ?? this.hubState.selectedServiceId,
      lastLaunchMode: patch.lastLaunchMode ?? this.hubState.lastLaunchMode,
      scrollOffset: patch.scrollOffset ?? this.hubState.scrollOffset
    };
    this.hubState = next;
    AppStorage.setOrCreate<HubState>('hubState', next);
  }

  private handleLaunch(item: AtomicServiceItem): void {
    this.syncState({ selectedServiceId: item.id, lastLaunchMode: item.launchStyle as string } as HubStatePatch);
    switch (item.launchStyle) {
      case LaunchStyle.FULL_SCREEN:
        this.fullLaunchItem = item;
        break;
      case LaunchStyle.HALF_SCREEN:
        this.halfLaunchItem = item;
        break;
      case LaunchStyle.WEB:
        this.navStack.pushPathByName('ServiceWebPage', new WebParams(item.webUrl ?? '', item.name));
        break;
    }
  }

  private dismissLaunch(): void {
    this.fullLaunchItem = null;
    this.halfLaunchItem = null;
    this.syncState({ lastLaunchMode: 'none' } as HubStatePatch);
  }

  @Builder
  launchPlaceholder(label: string, hint: string) {
    Row({ space: 8 }) {
      Image($r('app.media.app_icon'))
        .width(30)
        .height(30)
        .borderRadius(15)
        .backgroundColor($r('app.color.accent'))
        .padding(5)
      Column({ space: 1 }) {
        Text(label)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(hint)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('✕')
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .padding(8)
        .onClick(() => this.dismissLaunch())
    }
    .width('100%')
    .padding({ left: 12, right: 6, top: 10, bottom: 10 })
    .borderRadius(18)
    .backgroundColor($r('app.color.card_background'))
    .border({ width: 1, color: $r('app.color.accent') })
  }

  @Builder
  emptyState() {
    Column({ space: 6 }) {
      Text('🔍')
        .fontSize(26)
      Text('No services found')
        .fontSize(13)
        .fontColor($r('app.color.text_primary'))
      Text('Try another word or category')
        .fontSize(11)
        .fontColor($r('app.color.text_secondary'))
      Button('Clear filters')
        .fontSize(12)
        .height(30)
        .backgroundColor($r('app.color.chip_background'))
        .onClick(() => {
          this.keyword = '';
          this.selectedCategory = ALL_CATEGORY;
          this.syncState({ searchKeyword: '' } as HubStatePatch);
        })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
  }

  @Builder
  destinationMap(name: string) {
    if (name === 'ServiceWebPage') {
      ServiceWebDestination()
    }
  }

  build() {
    Stack() {
      Navigation(this.navStack) {
      ServiceFrame({
        frameTitle: 'Service Hub',
        subtitle: `${this.getFiltered().length} of ${this.services.length} services`,
        showTitle: true
      }) {
        Column({ space: 8 }) {
          if (this.barHeight > 0) {
            Blank().height(this.barHeight)
          }

          if (this.showContinuationBanner) {
            Row({ space: 6 }) {
              Text('⌚ Continued from your watch')
                .fontSize(11)
                .fontColor($r('app.color.banner_text'))
                .layoutWeight(1)
              Text('✕')
                .fontSize(11)
                .fontColor($r('app.color.banner_text'))
                .padding(4)
                .onClick(() => {
                  this.showContinuationBanner = false;
                })
            }
            .width('100%')
            .padding({ left: 10, right: 6, top: 6, bottom: 6 })
            .borderRadius(12)
            .backgroundColor($r('app.color.banner_background'))
          }

          AtomicServiceSearch({
            value: this.keyword,
            placeholder: 'Find a service',
            search: {
              onChange: (value: string) => {
                this.keyword = value;
                this.syncState({ searchKeyword: value } as HubStatePatch);
              },
              onSubmit: (value: string) => {
                this.keyword = value;
                this.syncState({ searchKeyword: value } as HubStatePatch);
              }
            } as SearchParams
          })
            .restoreId(1)

          Scroll() {
            Row({ space: 6 }) {
              ForEach(this.getCategories(), (cat: string) => {
                Text(cat)
                  .fontSize(11)
                  .fontWeight(this.selectedCategory === cat ? FontWeight.Medium : FontWeight.Normal)
                  .fontColor($r('app.color.text_primary'))
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .borderRadius(13)
                  .backgroundColor(this.selectedCategory === cat
                    ? $r('app.color.chip_selected')
                    : $r('app.color.chip_background'))
                  .onClick(() => {
                    this.selectedCategory = cat;
                  })
              }, (cat: string) => cat)
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(28)

          if (this.fullLaunchItem !== null) {
            FullScreenLaunchComponent({
              content: () => {
                this.launchPlaceholder(this.fullLaunchItem!.name, 'Tap to open full screen')
              },
              appId: this.fullLaunchItem!.appId,
              options: {},
              onTerminated: () => {
                this.dismissLaunch();
              },
              onError: (err) => {
                hilog.error(0x0000, TAG, 'Full-screen launch error: %{public}s', JSON.stringify(err));
              }
            })
              .width('100%')
          }

          if (this.halfLaunchItem !== null) {
            HalfScreenLaunchComponent({
              content: () => {
                this.launchPlaceholder(this.halfLaunchItem!.name, 'Tap for quick view')
              },
              appId: this.halfLaunchItem!.appId,
              options: {},
              onTerminated: () => {
                this.dismissLaunch();
              },
              onError: (err) => {
                hilog.error(0x0000, TAG, 'Half-screen launch error: %{public}s', JSON.stringify(err));
              }
            })
              .width('100%')
          }

          if (this.getFiltered().length === 0) {
            this.emptyState()
          } else {
            List({ space: 6, scroller: this.listScroller }) {
              ForEach(this.getFiltered(), (item: AtomicServiceItem) => {
                ListItem() {
                  ServiceCard({
                    item: item,
                    onCardClick: (it: AtomicServiceItem) => this.handleLaunch(it)
                  })
                }
              }, (item: AtomicServiceItem) => item.id)
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
            .fadingEdge(true)
            .onScrollIndex((first: number) => {
              this.syncState({ scrollOffset: first } as HubStatePatch);
            })
            .restoreId(2)
          }
        }
        .width('100%')
        .height('100%')
      }
      }
      .mode(NavigationMode.Stack)
      .navDestination(this.destinationMap)
      .hideTitleBar(true)
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
