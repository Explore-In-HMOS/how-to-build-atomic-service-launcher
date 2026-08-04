/**
 * EntryAbility.ets
 *
 * Demonstrates:
 *  - WindowStage lifecycle management: creation (onWindowStageCreate),
 *    foreground (onForeground), background (onBackground) and
 *    destruction (onWindowStageDestroy).
 *  - Distributed migration (watch -> phone handoff):
 *      * onContinue() packages hub state on the source (watch) side
 *      * onCreate()/onNewWant() with LaunchReason.CONTINUATION restores
 *        state on the target (phone) side
 *    Component-level state is re-attached via the Distributed Migration
 *    Identifier (restoreId) set on components in Index.ets.
 */
import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { HubState } from '../model/ServiceModel';

const TAG: string = 'WearServiceHub';
const DOMAIN: number = 0x0000;

export default class EntryAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'Ability onCreate, launchReason=%{public}d', launchParam.launchReason);
    if (launchParam.launchReason === AbilityConstant.LaunchReason.CONTINUATION) {
      this.restoreHubState(want);
      this.context.restoreWindowStage(new LocalStorage());
    }
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    if (launchParam.launchReason === AbilityConstant.LaunchReason.CONTINUATION) {
      this.restoreHubState(want);
    }
  }

  private restoreHubState(want: Want): void {
    const params = want.parameters as Record<string, Object> | undefined;
    if (!params) {
      return;
    }
    const state: HubState = {
      searchKeyword: (params['hub.searchKeyword'] as string) ?? '',
      selectedServiceId: (params['hub.selectedServiceId'] as string) ?? '',
      lastLaunchMode: (params['hub.lastLaunchMode'] as string) ?? 'none',
      scrollOffset: (params['hub.scrollOffset'] as number) ?? 0
    };
    AppStorage.setOrCreate<HubState>('hubState', state);
    AppStorage.setOrCreate<boolean>('isContinuation', true);
    hilog.info(DOMAIN, TAG, 'Restored hub state after migration: %{public}s', JSON.stringify(state));
  }

  onContinue(wantParam: Record<string, Object>): AbilityConstant.OnContinueResult {
    const state: HubState | undefined = AppStorage.get<HubState>('hubState');
    if (state) {
      wantParam['hub.searchKeyword'] = state.searchKeyword;
      wantParam['hub.selectedServiceId'] = state.selectedServiceId;
      wantParam['hub.lastLaunchMode'] = state.lastLaunchMode;
      wantParam['hub.scrollOffset'] = state.scrollOffset;
    }
    hilog.info(DOMAIN, TAG, 'onContinue: hub state packaged for handoff');
    return AbilityConstant.OnContinueResult.AGREE;
  }
  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'WindowStage CREATE');

    windowStage.on('windowStageEvent', (event: window.WindowStageEventType) => {
      switch (event) {
        case window.WindowStageEventType.SHOWN:
          hilog.info(DOMAIN, TAG, 'WindowStage event: SHOWN (foreground)');
          break;
        case window.WindowStageEventType.ACTIVE:
          hilog.info(DOMAIN, TAG, 'WindowStage event: ACTIVE (focused)');
          break;
        case window.WindowStageEventType.INACTIVE:
          hilog.info(DOMAIN, TAG, 'WindowStage event: INACTIVE (unfocused)');
          break;
        case window.WindowStageEventType.HIDDEN:
          hilog.info(DOMAIN, TAG, 'WindowStage event: HIDDEN (background)');
          break;
        default:
          break;
      }
    });

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'loadContent failed: %{public}s', JSON.stringify(err));
        return;
      }
      windowStage.getMainWindow().then((mainWindow: window.Window) => {
        mainWindow.setWindowLayoutFullScreen(true).catch(() => {
        });
      });
      hilog.info(DOMAIN, TAG, 'Content pages/Index loaded');
    });
  }

  onWindowStageRestore(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'WindowStage RESTORE (after migration)');
    windowStage.loadContent('pages/Index', () => {});
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'Ability FOREGROUND');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'Ability BACKGROUND');
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'WindowStage DESTROY');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'Ability onDestroy');
  }
}
