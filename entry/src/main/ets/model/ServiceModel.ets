/**
 * ServiceModel.ets
 * Data model for the atomic service hub.
 */

/** Launch presentation style for an atomic service entry. */
export enum LaunchStyle {
  FULL_SCREEN = 'full',
  HALF_SCREEN = 'half',
  WEB = 'web'
}

/** One discoverable atomic service in the hub. */
export class AtomicServiceItem {
  id: string;
  name: string;
  description: string;
  appId: string;
  icon: Resource | string;
  category: string;
  launchStyle: LaunchStyle;
  webUrl?: string;

  constructor(id: string, name: string, description: string, appId: string,
              icon: Resource | string, category: string,
              launchStyle: LaunchStyle, webUrl?: string) {
    this.id = id;
    this.name = name;
    this.description = description;
    this.appId = appId;
    this.icon = icon;
    this.category = category;
    this.launchStyle = launchStyle;
    this.webUrl = webUrl;
  }
}

export interface HubState {
  searchKeyword: string;
  selectedServiceId: string;
  lastLaunchMode: string;
  scrollOffset: number;
}

export interface HubStatePatch {
  searchKeyword?: string;
  selectedServiceId?: string;
  lastLaunchMode?: string;
  scrollOffset?: number;
}

export function getServiceCatalog(): AtomicServiceItem[] {
  return [
    new AtomicServiceItem('svc-weather', 'Weather Glance', 'Hourly forecast at a glance',
      '5765880207854649689', $r('app.media.app_icon'), 'Utilities', LaunchStyle.HALF_SCREEN),
    new AtomicServiceItem('svc-transit', 'Transit Times', 'Next bus and metro departures',
      '5765880207854633297', $r('app.media.app_icon'), 'Travel', LaunchStyle.HALF_SCREEN),
    new AtomicServiceItem('svc-fitness', 'Quick Workout', 'Guided 5-minute sessions',
      '5765880207854621146', $r('app.media.app_icon'), 'Health', LaunchStyle.FULL_SCREEN),
    new AtomicServiceItem('svc-meditate', 'Breathe', 'Immersive breathing exercise',
      '5765880207854699008', $r('app.media.app_icon'), 'Health', LaunchStyle.FULL_SCREEN),
    new AtomicServiceItem('svc-news', 'Micro News', 'Web headlines digest',
      '', $r('app.media.app_icon'), 'Reading', LaunchStyle.WEB, 'Your web page'),
    new AtomicServiceItem('svc-notes', 'Voice Notes', 'Capture a thought fast',
      '5765880207854612345', $r('app.media.app_icon'), 'Productivity', LaunchStyle.HALF_SCREEN)
  ];
}
